import '../domain/backup_cipher.dart';
import 'credit_repository.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import '../../../core/store/receipt_presentation.dart';

/// Portable logical snapshot of the current SQLite schema and managed brand files.
/// All replacement writes are inside one SQLite transaction. No database file is unlinked.
class RetailBackupRepository {
  static const maxBytes=80*1024*1024;
  final Future<Database> Function() _database;
  final Future<Directory> Function() _documents;
  RetailBackupRepository({Future<Database> Function()? database,
      Future<Directory> Function()? documents})
      : _database = database ?? (() => DatabaseHelper.instance.database),
        _documents = documents ?? getApplicationDocumentsDirectory;
  Future<List<String>> _tables(DatabaseExecutor tx)async{
    final rows=await tx.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY rowid");
    final names=rows.map((r)=>r['name'] as String).toList();
    // conversion trigger needs base unit first.
    if(names.remove('retail_product_units'))names.insert(names.indexOf('retail_product_base')+1,'retail_product_units');
    return names;
  }
  Future<Map<String,Object?>> _capture(DatabaseExecutor tx)async{
    final tables=await _tables(tx);
    final data=<String,Object?>{};final columns=<String,Object?>{};
    for(final table in tables){data[table]=await tx.query(table);columns[table]=(await tx.rawQuery('PRAGMA table_info("$table")')).map((r)=>r['name']).toList();}
    final seq=await tx.query('sqlite_sequence');
    final root=await _documents();
    final dir=Directory(p.join(root.path,'store_brand'));
    final assets=<String,String>{};var bytes=0;
    if(await dir.exists()){
      await for(final entry in dir.list(followLinks:false)){
        if(entry is! File || !RegExp(r'^[A-Za-z0-9_-]+\.png$').hasMatch(p.basename(entry.path)))continue;
        final size=await entry.length();bytes+=size;
        if(size>5*1024*1024||bytes>30*1024*1024)throw StateError('حجم ملفات الهوية أكبر من حد النسخة');
        assets[p.basename(entry.path)]=base64Encode(await entry.readAsBytes());
      }
    }
    return {'version':(columns['sales'] as List).contains(ReceiptPresentation.columns.first)?11:tables.contains('retail_credit_terms')?10:9,'created_at':DateTime.now().toIso8601String(),'columns':columns,'tables':data,'sequences':seq,'assets':assets,'source_root':root.path};
  }
  Uint8List _encode(Map<String,Object?> payload){
    final body=jsonEncode(payload);final hash=sha256.convert(utf8.encode(body)).toString();
    final bytes=Uint8List.fromList(utf8.encode(jsonEncode({'format':'universal-retail-v${payload['version']}','sha256':hash,'payload':body})));
    if(bytes.length>maxBytes)throw StateError('النسخة تتجاوز حد 80 MB');return bytes;
  }
  Map<String,dynamic> _decode(Uint8List bytes){
    if(bytes.length>maxBytes)throw StateError('ملف كبير جدًا');final envelope=jsonDecode(utf8.decode(bytes)) as Map<String,dynamic>;
    if(!['universal-retail-v6','universal-retail-v7','universal-retail-v8','universal-retail-v9','universal-retail-v10','universal-retail-v11'].contains(envelope['format'])||envelope['payload'] is! String)throw StateError('صيغة النسخة غير صالحة');
    final body=envelope['payload'] as String;
    if(sha256.convert(utf8.encode(body)).toString()!=envelope['sha256'])throw StateError('فشل تحقق SHA-256');
    final payload=jsonDecode(body) as Map<String,dynamic>;
    if(![6,7,8,9,10,11].contains(payload['version'])||envelope['format']!='universal-retail-v${payload['version']}')throw StateError('إصدار النسخة غير متوافق');return payload;
  }
  Future<Map<String,dynamic>> _read(Uint8List bytes,String password) async {
    if(bytes.length>maxBytes+BackupCipher.headerSize)throw StateError('ملف كبير جدًا');
    final encrypted=BackupCipher.isEncrypted(bytes);
    final payload=_decode(encrypted?await BackupCipher.decrypt(bytes,password):bytes);
    if(!encrypted&&payload['version']!=6)throw StateError('نسخ V7 وما بعدها يجب أن تكون مشفرة');
    if(payload['version']==6){
      // V6 contained these original count tables; their rows must not be reinterpreted.
      final columns=payload['columns'] as Map<String,dynamic>;
      final tables=payload['tables'] as Map<String,dynamic>;
      (columns['inventory_count_items'] as List).addAll(['counted','movement_checkpoint']);
      for(final row in tables['inventory_count_items'] as List){row['counted']=1;row['movement_checkpoint']=null;}
      columns['retail_field_history']=['id','field_id','product_id','event','before_value','after_value','actor_id','created_at'];
      columns['retail_held_carts']=['id','user_id','label','payload','created_at'];
      tables['retail_field_history']=[];tables['retail_held_carts']=[];
      payload['version']=7;
    }
    if(payload['version']==7){
      final columns=payload['columns'] as Map<String,dynamic>;
      final tables=payload['tables'] as Map<String,dynamic>;
      columns['retail_journals']=['id','source_type','source_id','currency','scale','actor_id','business_date','created_at'];
      columns['retail_journal_pairs']=['journal_id','line_no','debit_account','credit_account','amount_minor'];
      tables['retail_journals']=[];tables['retail_journal_pairs']=[];
      final extra=<String,List<String>>{
        'retail_batch_products':['product_id','enabled_at'],
        'retail_purchase_batch_info':['purchase_item_id','lot_number','produced_on','expires_on'],
        'retail_batches':['id','purchase_item_id','product_id','lot_number','produced_on','expires_on','initial_quantity','remaining_quantity','cost_minor'],
        'retail_batch_sales':['sale_item_id','batch_id','quantity','returned_quantity'],
        'retail_batch_returns':['return_id','sale_item_id','batch_id','quantity'],
      };
      for(final e in extra.entries){columns[e.key]=e.value;tables[e.key]=[];}
      (columns['retail_money_items'] as List).add('cost_total_minor');
      for(final row in tables['retail_money_items'] as List){row['cost_total_minor']=null;}
      payload['version']=8;
    }
    if (payload['version']==8) {
      final columns=payload['columns'] as Map<String,dynamic>;
      final tables=payload['tables'] as Map<String,dynamic>;
      columns['retail_purchase_returns']=['id','request_id','purchase_item_id','quantity','amount_minor','currency','actor_id','reason','created_at'];
      tables['retail_purchase_returns']=[];
      payload['version']=9;
    }
    final targetDb = await _database();
    final target=await _tables(targetDb);
    final targetColumns=await targetDb.rawQuery('PRAGMA table_info(sales)');
    final hasReceipt=targetColumns.any((row)=>row['name']==ReceiptPresentation.columns.first);
    if(payload['version']==9 && target.contains('retail_credit_terms')){
      final columns=payload['columns'] as Map<String,dynamic>;
      final tables=payload['tables'] as Map<String,dynamic>;
      const additions=<String,List<String>>{
        'retail_credit_limits':['customer_id','limit_minor'],
        'retail_credit_terms':['debt_id','sale_id','currency','initial_minor','cash_minor','wallet_minor','wallet_id','due_date'],
        'retail_credit_receipts':['id','request_id','debt_id','payment_id','amount_minor','actor_id','business_date','created_at'],
        'retail_credit_refund_allocations':['return_id','debt_id','account','amount_minor'],
      };
      for(final e in additions.entries){columns[e.key]=e.value;tables[e.key]=[];}
      payload['version']=10;
    }
    if (payload['version']==10 && hasReceipt) {
      final columns=payload['columns'] as Map<String,dynamic>;
      final tables=payload['tables'] as Map<String,dynamic>;
      (columns['sales'] as List).addAll(ReceiptPresentation.columns);
      for(final row in tables['sales'] as List) {
        for(final column in ReceiptPresentation.columns) { row[column]=null; }
      }
      payload['version']=11;
    }
    if(payload['version']!=(hasReceipt?11:target.contains('retail_credit_terms')?10:9))throw StateError('إصدار النسخة أحدث من مخطط التطبيق');
    return payload;
  }
  Future<Uint8List> export(String password)async {
    final raw=await (await _database()).transaction((tx)async{await StoreProvider.requireManager(tx);return _encode(await _capture(tx));});
    return BackupCipher.encrypt(raw,password);
  }
  Future<Map<String,int>> inspect(Uint8List bytes,String password)async{
    final d=await _database();await StoreProvider.requireManager(d);final payload=await _read(bytes,password);await _validate(d,payload);
    final tables=payload['tables'] as Map<String,dynamic>;return {for(final e in tables.entries)e.key:(e.value as List).length};
  }
  Future<void> _validate(DatabaseExecutor tx,Map<String,dynamic> payload)async{
    final tables=payload['tables'] as Map<String,dynamic>;final columns=payload['columns'] as Map<String,dynamic>;
    final names=await _tables(tx);if(tables.length!=names.length||!names.every(tables.containsKey)||columns.length!=names.length)throw StateError('مخطط غير مطابق');
    for(final table in names){
      final actual=(await tx.rawQuery('PRAGMA table_info("$table")')).map((r)=>r['name'] as String).toList();
      final saved=(columns[table] as List).cast<String>();
      if(jsonEncode(actual)!=jsonEncode(saved))throw StateError('أعمدة غير متوافقة: $table');
      for(final item in tables[table] as List){final row=item as Map<String,dynamic>;if(row.length!=actual.length||!actual.every(row.containsKey)||row.values.any((v)=>v!=null&&v is! String&&v is! num))throw StateError('سجل غير صالح: $table');}
    }
    if(!(tables['users'] as List).any((u)=>u['role']=='manager'&&u['is_active']==1))throw StateError('لا يوجد مدير نشط في النسخة');
    final assets=payload['assets'] as Map<String,dynamic>;
    var size=0;
    for(final e in assets.entries){if(!RegExp(r'^[A-Za-z0-9_-]+\.png$').hasMatch(e.key))throw StateError('اسم ملف غير آمن');final data=base64Decode(e.value as String);size+=data.length;if(data.length<8||data.length>5*1024*1024||size>30*1024*1024||data[0]!=137||data[1]!=80||data[2]!=78||data[3]!=71)throw StateError('ملف صورة غير صالح');}
    for(final s in payload['sequences'] as List){if(s is! Map||!names.contains(s['name'])||s['seq'] is! int||(s['seq'] as int)<0)throw StateError('عداد غير صالح');}
  }
  Future<String> restore(Uint8List bytes,String password)async{
    final payload=await _read(bytes,password);
    final staged=<File>[];
    try {
      return await (await _database()).transaction((tx)async{
      await StoreProvider.requireManager(tx);await _validate(tx,payload);
      final root=await _documents();final backupDir=Directory(p.join(root.path,'retail_safety'));await backupDir.create(recursive:true);
      final safety=File(p.join(backupDir.path,'before_restore_${const Uuid().v4()}.retailbackup'));
      await safety.writeAsBytes(await BackupCipher.encrypt(_encode(await _capture(tx)),password),flush:true);
      final dir=Directory(p.join(root.path,'store_brand'));await dir.create(recursive:true);
      final assets=payload['assets'] as Map<String,dynamic>;final mapped=<String,String>{};
      for(final e in assets.entries){final file=File(p.join(dir.path,'${const Uuid().v4()}.png'));staged.add(file);await file.writeAsBytes(base64Decode(e.value as String),flush:true);mapped[e.key]=file.path;}
      final source=payload['source_root'] as String;
      String? remap(Object? value){if(value is! String||value.isEmpty)return null;final normalized=value.replaceAll('\\','/');final base=normalized.split('/').last;final prefix=source.replaceAll('\\','/');if(!normalized.startsWith('$prefix/store_brand/'))return null;return mapped[base];}
      final names=await _tables(tx);final data=payload['tables'] as Map<String,dynamic>;
      // Foreign keys are checked before commit; tables and schema are never dropped.
      await tx.execute('PRAGMA defer_foreign_keys = ON');
      for(final table in names.reversed){await tx.delete(table);}
      for(final table in names){for(final item in data[table] as List){
        final row=Map<String,Object?>.from(item as Map);
        if(table=='store_settings'&&row['key']=='brand_logo'){final value=row['value'];if(value is String&&value.isNotEmpty)row['value']=remap(value)??'';}
        if(table=='sales'&&row['receipt_logo_snapshot']!=null){final value=row['receipt_logo_snapshot'];if(value is String&&value.isNotEmpty)row['receipt_logo_snapshot']=remap(value)??'';}
        if(table=='products'&&row['image_url']!=null){final value=remap(row['image_url']);if(value!=null)row['image_url']=value;}
        if(table=='retail_field_values'){final value=remap(row['value']);if(value!=null)row['value']=value;}
        await tx.insert(table,row);
      }}
      await tx.delete('sqlite_sequence');for(final item in payload['sequences'] as List){await tx.insert('sqlite_sequence',Map<String,Object?>.from(item as Map));}
      if((await tx.rawQuery('PRAGMA foreign_key_check')).isNotEmpty)throw StateError('فشل تحقق العلاقات؛ تم التراجع');
      final mismatch=await tx.rawQuery('SELECT p.id FROM retail_batch_products t JOIN products p ON p.id=t.product_id WHERE p.quantity<>COALESCE((SELECT SUM(b.remaining_quantity) FROM retail_batches b WHERE b.product_id=p.id),0)');
      if(mismatch.isNotEmpty)throw StateError('رصيد الدفعات غير مطابق؛ تم التراجع');
      final allocations=await tx.rawQuery('SELECT a.sale_item_id FROM retail_batch_sales a WHERE a.returned_quantity<>COALESCE((SELECT SUM(r.quantity) FROM retail_batch_returns r WHERE r.sale_item_id=a.sale_item_id AND r.batch_id=a.batch_id),0)');
      if(allocations.isNotEmpty)throw StateError('تخصيص المرتجعات غير مطابق؛ تم التراجع');
      final creditMismatch=await tx.rawQuery("SELECT r.id FROM retail_purchase_returns r JOIN purchase_items i ON i.id=r.purchase_item_id JOIN purchases o ON o.id=i.purchase_id WHERE ABS(r.amount_minor-i.unit_cost*100*r.quantity)>0.00001 OR NOT EXISTS(SELECT 1 FROM retail_journals j JOIN retail_journal_pairs p ON p.journal_id=j.id WHERE j.source_type='purchase_return' AND j.source_id=r.id AND j.currency=r.currency AND p.amount_minor=r.amount_minor AND p.debit_account='2000:SUPPLIER:'||o.supplier_id AND p.credit_account='1200:INVENTORY')");
      if(creditMismatch.isNotEmpty)throw StateError('إشعارات المورد غير مطابقة للقيود؛ تم التراجع');
      if(names.contains('retail_credit_terms'))await CreditRepository.verifyBalances(tx);
      final integrity=await tx.rawQuery('PRAGMA integrity_check');if(integrity.length!=1||integrity.first.values.first!='ok')throw StateError('فشل فحص قاعدة البيانات');
      return safety.path;
      });
    } catch (error) {
      final failures=<String>[];
      for (final file in staged) {
        try { if (await file.exists()) await file.delete(); }
        catch (cleanupError) { failures.add(file.path); }
      }
      if (failures.isNotEmpty) {
        throw StateError('$error؛ تعذر حذف ${failures.length} من ملفات الصور المؤقتة');
      }
      rethrow;
    }
  }
}
