import 'batch_repository.dart';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/auth/session_manager.dart';
import '../../../core/store/store_provider.dart';
import '../../../core/rbac/permission.dart';
import '../domain/retail_rules.dart';
import '../domain/variant_matrix.dart';

class RetailRepository {
  final DatabaseHelper db;
  RetailRepository([DatabaseHelper? helper]) : db = helper ?? DatabaseHelper.instance;
  static const uuid = Uuid();
  static Future<int> require(DatabaseExecutor tx, Permission permission) async {
    final token = await SessionManager.instance.getSessionToken();
    if (token == null) throw StateError('يلزم تسجيل الدخول');
    final rows = await tx.query('users', where: 'uuid=? AND is_active=1', whereArgs: [token]);
    if (rows.isEmpty) throw StateError('المستخدم غير نشط');
    final user = rows.single;
    final id = user['id'] as int;
    if (user['role'] == 'manager') return id;
    final overrides = await tx.query('user_permissions', where: 'user_id=? AND permission=?', whereArgs: [id,permission.value]);
    final allowed = overrides.isEmpty ? DefaultPermissions.workerPermissions.contains(permission) : overrides.single['granted'] == 1;
    if (!allowed) throw StateError('غير مصرح: ${permission.label}');
    return id;
  }
  static Future<bool> allowed(DatabaseExecutor tx, Permission permission) async {
    try { await require(tx, permission); return true; } on StateError { return false; }
  }
  Future<void> audit(DatabaseExecutor tx, int actor, String entity, int? id, String action, String details) async {
    final session=await SessionManager.instance.auditSessionId(actor);
    await tx.insert('audit_logs', {'uuid':uuid.v4(),'user_id':actor,'entity_type':entity,'entity_id':id,'action':action,'description':details, if (session!=null) 'device_info':'session:$session'});
  }
  Future<List<Map<String,Object?>>> businesses() async => (await db.database).query('retail_businesses', orderBy:'name');
  Future<void> addBusiness(String name) async => db.transaction((tx) async {
    final actor = await StoreProvider.requireManager(tx);
    if (name.trim().isEmpty || name.length>100) throw ArgumentError('اسم النشاط غير صالح');
    final id=await tx.insert('retail_businesses',{'name':name.trim()});
    await audit(tx,actor,'retail_businesses',id,'create',name);
  });
  Future<int?> activeBusiness() async {
    final rows=await (await db.database).query('store_settings',where:'key=?',whereArgs:['retail_business_id']);
    if(rows.isNotEmpty)return int.tryParse(rows.first['value'] as String? ?? '');
    final settings=await (await db.database).query('store_settings');
    final map={for(final r in settings)r['key']:r['value']};
    final type=map['business_type'];
    final names={'general':'متجر عام','grocery':'بقالة','shoes':'أحذية','toys':'ألعاب','bags':'حقائب','clothing':'ملابس','perfume':'عطور','electronics':'إلكترونيات','home':'أدوات منزلية'};
    final name=type=='custom'?map['business_custom']:names[type];
    final match=await (await db.database).query('retail_businesses',where:'name=? COLLATE NOCASE',whereArgs:[name]);
    return match.isEmpty?null:match.single['id'] as int;
  }
  Future<void> selectBusiness(int id) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    final rows=await tx.query('retail_businesses',where:'id=? AND active=1',whereArgs:[id]);
    if(rows.isEmpty) throw StateError('النشاط غير متاح');
    Future<void> set(String key,String value) async {
      final n=await tx.update('store_settings',{'value':value},where:'key=?',whereArgs:[key]);
      if(n==0)await tx.insert('store_settings',{'key':key,'value':value});
    }
    await set('retail_business_id','$id');
    await set('business_type','custom');
    await set('business_custom',rows.single['name'] as String);
    await audit(tx,actor,'retail_businesses',id,'select','Activity changed without deleting products');
  });
  Future<List<Map<String,Object?>>> fields() async => (await db.database).query('retail_fields',orderBy:'position,id');
  Future<void> saveField({int? id, required String name, required String kind, required List<String> options, required bool requiredField, required bool active, required int position, int? categoryId, int? businessId, String pattern=''}) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    if(name.trim().isEmpty || name.length>100 || !RetailRules.kinds.contains(kind) || position<0 || pattern.length>120) throw ArgumentError('تعريف غير صالح');
    if(pattern.isNotEmpty) RegExp(pattern);
    if(options.any((v)=>v.trim().isEmpty||v.contains(',')||v.length>200)||options.toSet().length!=options.length)throw ArgumentError('خيارات غير صالحة أو مكررة');
    if(['choice','multi'].contains(kind) && options.isEmpty) throw ArgumentError('أدخل الخيارات');
    Map<String,Object?>? previous;
    if(id!=null){
      final old=(await tx.query('retail_fields',where:'id=?',whereArgs:[id])).single;
      previous=old;
      final used=await tx.query('retail_field_values',where:'field_id=?',whereArgs:[id],limit:1);
      if(used.isNotEmpty && (old['kind']!=kind || old['options']!=jsonEncode(options) || old['category_id']!=categoryId || old['business_id']!=businessId)) throw StateError('أنشئ تعريفًا جديدًا بدل تغيير معنى القيم المحفوظة');
    }
    final data={'name':name.trim(),'kind':kind,'options':jsonEncode(options),'required':requiredField?1:0,'active':active?1:0,'position':position,'category_id':categoryId,'business_id':businessId,'pattern':pattern};
    if(id==null){id=await tx.insert('retail_fields',data);}else{await tx.update('retail_fields',data,where:'id=?',whereArgs:[id]);}
    await tx.insert('retail_field_history', {'field_id':id,'event':'definition','before_value':previous==null?null:jsonEncode(previous),'after_value':jsonEncode(data),'actor_id':actor,'created_at':DateTime.now().toIso8601String()});
    await audit(tx,actor,'retail_fields',id,'save',name);
  });
  Future<List<Map<String,Object?>>> fieldsFor(DatabaseExecutor tx, int? categoryId, int? productId) async {
    final b=await tx.query('store_settings',where:'key=?',whereArgs:['retail_business_id']);
    final business=b.isEmpty?null:int.tryParse(b.first['value'] as String? ?? '');
    return tx.rawQuery('SELECT f.*, v.value FROM retail_fields f LEFT JOIN retail_field_values v ON v.field_id=f.id AND v.product_id=? WHERE f.active=1 AND (f.category_id IS NULL OR f.category_id=?) AND (f.business_id IS NULL OR f.business_id=?) ORDER BY f.position,f.id',[productId,categoryId,business]);
  }
  Future<List<Map<String,Object?>>> draftFields(int? categoryId,int? productId) async {
    final d=await db.database; await StoreProvider.requireManager(d);
    return fieldsFor(d,categoryId,productId);
  }
  Future<List<Map<String,Object?>>> productFields(int productId) async {
    final d=await db.database;
    final product=(await d.query('products',where:'id=?',whereArgs:[productId])).single;
    return fieldsFor(d,product['category_id'] as int?,productId);
  }
  Future<void> saveValuesInTransaction(DatabaseExecutor tx,int actor,int productId,Map<int,String> values) async {
    final product=(await tx.query('products',where:'id=?',whereArgs:[productId])).single;
    final fields=await fieldsFor(tx,product['category_id'] as int?,productId);
    final applicable=fields.map((f)=>f['id'] as int).toSet();
    if(values.keys.any((id)=>!applicable.contains(id)))throw StateError('تغيرت تعريفات الحقول؛ أعد فتح النموذج');
    for(final f in fields){
      final id=f['id'] as int;
      final previous=f['value'] as String?;
      final value=RetailRules.validateField(f,values[id]??previous??'');
      if(f['kind']=='image'&&value.isNotEmpty){final root=await getApplicationDocumentsDirectory();final directory=p.join(root.path,'store_brand');if(!p.isWithin(directory,value)||!await File(value).exists())throw StateError('الصورة يجب أن تكون من ملفات التطبيق المدارة');}
      if(previous==value || (previous==null&&value.isEmpty))continue;
      final time=DateTime.now().toIso8601String();
      await tx.insert('retail_field_values',{'product_id':productId,'field_id':id,'value':value,'updated_at':time},conflictAlgorithm:ConflictAlgorithm.replace);
      await tx.insert('retail_field_history',{'field_id':id,'product_id':productId,'event':'value','before_value':previous,'after_value':value,'actor_id':actor,'created_at':time});
    }
  }
  Future<void> saveValues(int productId, Map<int,String> values) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    await saveValuesInTransaction(tx,actor,productId,values);
    await audit(tx,actor,'products',productId,'fields','Dynamic values saved');
  });
  Future<List<Map<String,Object?>>> fieldHistory(int fieldId) async {
    final d=await db.database; await StoreProvider.requireManager(d);
    return d.query('retail_field_history',where:'field_id=?',whereArgs:[fieldId],orderBy:'id DESC',limit:200);
  }
  Future<Map<int,String>> searchValues() async {
    final rows=await (await db.database).rawQuery('SELECT v.product_id, GROUP_CONCAT(v.value,\' \') AS text FROM retail_field_values v JOIN retail_fields f ON f.id=v.field_id WHERE f.active=1 GROUP BY v.product_id');
    return {for(final r in rows) r['product_id'] as int: r['text'] as String? ?? ''};
  }
  Future<List<Map<String,Object?>>> variants(int parent) async => (await db.database).rawQuery('SELECT p.*,v.attributes FROM retail_variants v JOIN products p ON p.id=v.product_id WHERE v.parent_id=? ORDER BY p.name',[parent]);
  Future<void> addVariant(int parent,{required String attributes,required String sku,required String barcode,required String purchase,required String sale,required int minimum}) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    await _insertVariant(tx,actor,parent,attributes:attributes,sku:sku,barcode:barcode,purchase:purchase,sale:sale,minimum:minimum);
  });
  // A legacy duplicated barcode can stay untouched, but new/changed codes must be unique.
  static Future<void> ensureBarcodeAvailable(DatabaseExecutor tx, String? barcode, {int? exceptId}) async {
    final code = barcode?.trim() ?? '';
    if (code.isEmpty) return;
    if (code.length > 128) throw ArgumentError('الباركود طويل جدًا');
    final rows = await tx.rawQuery('SELECT id FROM products WHERE TRIM(barcode)=? COLLATE NOCASE AND (? IS NULL OR id<>?) LIMIT 1',[code,exceptId,exceptId]);
    if (rows.isNotEmpty) throw StateError('الباركود مستخدم في منتج آخر');
  }

  static Future<String> newInternalBarcode(DatabaseExecutor tx) async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = 'INT-${uuid.v4().replaceAll('-', '').toUpperCase()}';
      if ((await tx.rawQuery('SELECT id FROM products WHERE TRIM(barcode)=? COLLATE NOCASE LIMIT 1',[code])).isEmpty) return code;
    }
    throw StateError('تعذر إنشاء باركود غير مكرر');
  }

  Future<void> bulkVariantPrices(int parent, {required String sale, String? minimum}) => db.transaction((tx) async {
    await updateVariantPrices(tx,parent,sale:sale,minimum:minimum);
  });

  static Future<void> updateVariantPrices(Transaction tx,int parent,{required String sale,String? minimum}) async {
    final actor=await StoreProvider.requireManager(tx);
    final price=RetailRules.scaled(sale,2);
    final min=minimum==null||minimum.trim().isEmpty?null:int.parse(minimum);
    if (min!=null && (min<0||min>2147483647)) throw ArgumentError('حد إعادة الطلب غير صالح');
    final rows=await tx.rawQuery('SELECT p.id,p.sale_price,p.min_quantity_alert FROM products p JOIN retail_variants v ON v.product_id=p.id WHERE v.parent_id=? AND p.is_active=1',[parent]);
    if (rows.isEmpty) throw StateError('لا توجد متغيرات نشطة');
    for (final row in rows) {
      final pid=row['id'] as int;
      await tx.update('products',{'sale_price':price/100,if(min!=null)'min_quantity_alert':min,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[pid]);
      await RetailRepository().audit(tx,actor,'products',pid,'bulk_variant_price','${row['sale_price']} → ${price/100}; min ${row['min_quantity_alert']} → ${min??row['min_quantity_alert']}');
    }
  }

  Future<void> fillVariantBarcodes(int parent) => db.transaction((tx) => assignVariantBarcodes(tx,parent));
  static Future<void> assignVariantBarcodes(Transaction tx,int parent) async {
    final actor=await StoreProvider.requireManager(tx);
    final rows=await tx.rawQuery("SELECT p.id FROM products p JOIN retail_variants v ON v.product_id=p.id WHERE v.parent_id=? AND p.is_active=1 AND (p.barcode IS NULL OR TRIM(p.barcode)='')",[parent]);
    if(rows.isEmpty) throw StateError('لا توجد متغيرات نشطة بلا باركود');
    for(final row in rows) {
      final pid=row['id'] as int;
      final code=await newInternalBarcode(tx);
      await tx.update('products',{'barcode':code,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[pid]);
      await RetailRepository().audit(tx,actor,'products',pid,'internal_barcode',code);
    }
  }

  Future<void> _insertVariant(DatabaseExecutor tx,int actor,int parent,{required String attributes,required String sku,required String barcode,required String purchase,required String sale,required int minimum,Map<String,String> axisValues=const {}}) async {
    final p=(await tx.query('products',where:'id=? AND is_active=1',whereArgs:[parent])).single;
    final a=attributes.trim();
    if(a.isEmpty || a.length>150 || minimum<0) throw ArgumentError('خصائص المتغير غير صالحة');
    final buy=RetailRules.scaled(purchase,2), sell=RetailRules.scaled(sale,2);
    await ensureBarcodeAvailable(tx,barcode);
    final id=await tx.insert('products',{'uuid':uuid.v4(),'name':'${p['name']} — $a','sku':sku.trim().isEmpty?null:sku.trim(),'barcode':barcode.trim().isEmpty?null:barcode.trim(),'category_id':p['category_id'],'supplier_id':p['supplier_id'],'purchase_price':buy/100,'sale_price':sell/100,'quantity':0,'min_quantity_alert':minimum,'created_by':actor});
    await tx.insert('retail_variants',{'product_id':id,'parent_id':parent,'attributes':a});
    final inherited=await fieldsFor(tx,p['category_id'] as int?,parent);
    await saveValuesInTransaction(tx,actor,id,{for(final f in inherited) if(axisValues.containsKey(f['name'])) f['id'] as int:axisValues[f['name']]! else if(f['value']!=null) f['id'] as int:f['value'] as String});
    final base=await tx.query('retail_product_base',where:'product_id=?',whereArgs:[parent]);
    if(base.isNotEmpty){
      await tx.insert('retail_product_base',{'product_id':id,'unit_id':base.single['unit_id']});
      for(final row in await tx.query('retail_product_units',where:'product_id=?',whereArgs:[parent])){
        await tx.insert('retail_product_units',{...row,'product_id':id});
      }
    }
    await audit(tx,actor,'products',id,'variant','Variant created with zero stock');
  }
  Future<void> generateVariants(int parent,{required String definition,required String purchase,required String sale,required int minimum}) async {
    final combinations=VariantMatrix.generate(definition);
    await db.transaction((tx) async {
      final actor=await StoreProvider.requireManager(tx);
      final existing=(await tx.query('retail_variants',where:'parent_id=?',whereArgs:[parent])).map((r)=>r['attributes']).toSet();
      for(final attributes in combinations){
        if(existing.contains(attributes))continue;
        final values={for(final part in attributes.split(' | '))part.split('=').first:part.split('=').last};
        await _insertVariant(tx,actor,parent,attributes:attributes,sku:'V-$parent-${uuid.v4()}',barcode:await newInternalBarcode(tx),purchase:purchase,sale:sale,minimum:minimum,axisValues:values);
      }
    });
  }
  Future<List<Map<String,Object?>>> units() async => (await db.database).query('retail_units',orderBy:'name');
  Future<void> addUnit(String name,String dimension) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    if(name.trim().isEmpty || dimension.trim().isEmpty || name.length>60 || dimension.length>60) throw ArgumentError('وحدة غير صالحة');
    final id=await tx.insert('retail_units',{'name':name.trim(),'dimension':dimension.trim()});
    await audit(tx,actor,'retail_units',id,'create',name);
  });
  Future<List<Map<String,Object?>>> productUnits(int id) async => (await db.database).rawQuery('SELECT u.id,u.name,1 AS numerator,1 AS denominator,1 AS is_base FROM retail_product_base b JOIN retail_units u ON u.id=b.unit_id WHERE b.product_id=? UNION ALL SELECT u.id,u.name,m.numerator,m.denominator,0 AS is_base FROM retail_product_units m JOIN retail_units u ON u.id=m.unit_id WHERE m.product_id=? ORDER BY is_base DESC,name',[id,id]);
  Future<void> setBase(int productId,int unitId) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    final exists=await tx.query('retail_product_base',where:'product_id=?',whereArgs:[productId]);
    if(exists.isNotEmpty) throw StateError('وحدة المخزون الأساسية مثبتة لحماية السجلات');
    await tx.insert('retail_product_base',{'product_id':productId,'unit_id':unitId});
    await audit(tx,actor,'products',productId,'base_unit','Base unit labeled; historical quantities not converted');
  });
  Future<void> addConversion(int productId,int unitId,int numerator,int denominator) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    final b=(await tx.query('retail_product_base',where:'product_id=?',whereArgs:[productId])).single;
    if(b['unit_id']==unitId || numerator<=0 || denominator<=0 || numerator>1000000000 || denominator>1000000000) throw ArgumentError('تحويل غير صالح');
    await tx.insert('retail_product_units',{'product_id':productId,'unit_id':unitId,'numerator':numerator,'denominator':denominator});
    await audit(tx,actor,'products',productId,'conversion','$numerator/$denominator');
  });
  Future<void> adjustStock(int productId,int target,String reason) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    if(target<0 || reason.trim().isEmpty) throw ArgumentError('الكمية والسبب مطلوبان');
    final p=(await tx.query('products',where:'id=?',whereArgs:[productId])).single;
    final before=p['quantity'] as int;
    await BatchRepository.guardAdjustment(tx,productId,before,target);
    if(target==before) return;
    await tx.update('products',{'quantity':target,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[productId]);
    await tx.insert('inventory_movements',{'uuid':uuid.v4(),'product_id':productId,'movement_type':'ADJUSTMENT','quantity':target-before,'quantity_before':before,'quantity_after':target,'reason':reason.trim(),'created_by':actor});
    await audit(tx,actor,'products',productId,'stock_adjustment','$before → $target: $reason');
  });
  Future<List<Map<String,Object?>>> movements(int productId) async => (await db.database).query('inventory_movements',where:'product_id=?',whereArgs:[productId],orderBy:'id DESC',limit:100);
  Future<List<Map<String,Object?>>> fieldReport() async {
    final d=await db.database;await StoreProvider.requireManager(d);
    return d.rawQuery('SELECT p.name AS product_name,f.name AS field_name,v.value,f.active FROM retail_field_values v JOIN products p ON p.id=v.product_id JOIN retail_fields f ON f.id=v.field_id ORDER BY p.name,f.position LIMIT 500');
  }
  Future<List<Map<String,Object?>>> workers() async { final d=await db.database; await StoreProvider.requireManager(d); return d.query('users',columns:['id','full_name'],where:"role='worker' AND is_active=1",orderBy:'full_name'); }
  Future<Map<String,bool>> permissions(int id) async {final d=await db.database;await StoreProvider.requireManager(d);return {for(final r in await d.query('user_permissions',where:'user_id=?',whereArgs:[id])) r['permission'] as String:r['granted']==1};}
  Future<void> setPermission(int id,Permission p,bool grant) async => db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    if((await tx.query('users',where:"id=? AND role='worker'",whereArgs:[id])).isEmpty) throw StateError('العامل غير موجود');
    await tx.insert('user_permissions',{'user_id':id,'permission':p.value,'granted':grant?1:0},conflictAlgorithm:ConflictAlgorithm.replace);
    await audit(tx,actor,'users',id,'permission','${p.value}: $grant');
  });
}
