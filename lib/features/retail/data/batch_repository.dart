import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import '../domain/retail_rules.dart';
import '../domain/journal_rules.dart';
import 'journal_repository.dart';
import 'retail_repository.dart';

/// Batch quantities are a breakdown of products.quantity, never extra stock.
/// Enable only for a product with no previous purchase/sale and zero stock.
class BatchRepository {
  final db=DatabaseHelper.instance;
  static const uuid=Uuid();
  static String today()=>DateTime.now().toIso8601String().substring(0,10);
  static Future<bool> tracked(DatabaseExecutor tx,int id)async =>
    (await tx.query('retail_batch_products',where:'product_id=?',whereArgs:[id])).isNotEmpty;
  Future<bool> enabled(int id)async{final d=await db.database;await StoreProvider.requireManager(d);return tracked(d,id);}
  Future<void> enable(int id)async=>db.transaction((tx)async{
    final actor=await StoreProvider.requireManager(tx);
    if(await tracked(tx,id))return;
    final p=(await tx.query('products',where:'id=? AND is_active=1',whereArgs:[id])).single;
    if(p['quantity']!=0||(await tx.query('sale_items',where:'product_id=?',whereArgs:[id],limit:1)).isNotEmpty||(await tx.query('purchase_items',where:'product_id=?',whereArgs:[id],limit:1)).isNotEmpty)throw StateError('فعّل الدفعات قبل أول شراء أو بيع، وعلى مخزون صفر فقط');
    await tx.insert('retail_batch_products',{'product_id':id,'enabled_at':DateTime.now().toIso8601String()});
    await RetailRepository().audit(tx,actor,'products',id,'batch_enable','Batch tracking enabled');
  });
  static String validDate(String value){
    final d=DateTime.tryParse(value);
    if(d==null||!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)||d.toIso8601String().substring(0,10)!=value)throw const FormatException('التاريخ بصيغة YYYY-MM-DD');
    return value;
  }
  static Future<void> savePurchaseInfo(DatabaseExecutor tx,int lineId,int productId,Map<String,Object?> data)async{
    if(!await tracked(tx,productId))return;
    final lot=(data['lot_number'] as String? ?? '').trim();
    final produced=(data['produced_on'] as String? ?? '').trim();
    final expiry=validDate((data['expires_on'] as String? ?? '').trim());
    if(lot.isEmpty||lot.length>100||expiry.compareTo(today())<0||(produced.isNotEmpty&&(validDate(produced).compareTo(expiry)>0||produced.compareTo(today())>0)))throw ArgumentError('بيانات الدفعة أو تاريخ الصلاحية غير صالح');
    await tx.insert('retail_purchase_batch_info',{'purchase_item_id':lineId,'lot_number':lot,'produced_on':produced.isEmpty?null:produced,'expires_on':expiry});
  }
  static Future<void> verifyQuantity(DatabaseExecutor tx,int id,int expected)async{
    final actual=(await tx.rawQuery('SELECT COALESCE(SUM(remaining_quantity),0) AS n FROM retail_batches WHERE product_id=?',[id])).single['n'];
    if(actual!=expected)throw StateError('رصيد الدفعات غير مطابق للمخزون؛ يلزم التدقيق');
  }
  static Future<void> receive(DatabaseExecutor tx,Map<String,Object?> item,int before)async{
    final id=item['product_id'] as int;
    if(!await tracked(tx,id))return;
    await verifyQuantity(tx,id,before);
    final info=(await tx.query('retail_purchase_batch_info',where:'purchase_item_id=?',whereArgs:[item['id']])).single;
    if((info['expires_on'] as String).compareTo(today())<0)throw StateError('لا يمكن استلام دفعة منتهية');
    await tx.insert('retail_batches',{'purchase_item_id':item['id'],'product_id':id,'lot_number':info['lot_number'],'produced_on':info['produced_on'],'expires_on':info['expires_on'],'initial_quantity':item['quantity'],'remaining_quantity':item['quantity'],'cost_minor':RetailRules.minor(item['unit_cost'] as num)});
  }
  /// Allocate earliest expiry first; on failure the caller's sale rolls back.
  static Future<int?> sell(DatabaseExecutor tx,int product,int saleItem,int qty,int before)async{
    if(!await tracked(tx,product))return null;
    await verifyQuantity(tx,product,before);
    final rows=await tx.query('retail_batches',where:'product_id=? AND remaining_quantity>0 AND expires_on>=?',whereArgs:[product,today()],orderBy:'expires_on,id');
    var left=qty,cost=0;
    for(final row in rows){
      if(left==0)break;
      final available=row['remaining_quantity'] as int;
      final take=left<available?left:available;
      cost+=RetailRules.lineMinor(row['cost_minor'] as int,take);
      if(cost>9000000000000)throw StateError('تكلفة الدفعات كبيرة جدًا');
      await tx.update('retail_batches',{'remaining_quantity':available-take},where:'id=?',whereArgs:[row['id']]);
      await tx.insert('retail_batch_sales',{'sale_item_id':saleItem,'batch_id':row['id'],'quantity':take});
      left-=take;
    }
    if(left!=0)throw StateError('المخزون غير المنتهي غير كافٍ');
    return cost;
  }
  /// Returns restore the original batch, even if now expired (not sellable).
  static Future<int?> restore(DatabaseExecutor tx,int product,int saleItem,int returnId,int qty,int before)async{
    if(!await tracked(tx,product))return null;
    await verifyQuantity(tx,product,before);
    final rows=await tx.rawQuery('SELECT a.*,b.remaining_quantity,b.cost_minor FROM retail_batch_sales a JOIN retail_batches b ON b.id=a.batch_id WHERE a.sale_item_id=? ORDER BY b.expires_on,b.id',[saleItem]);
    var left=qty,cost=0;
    for(final row in rows){
      if(left==0)break;
      final available=(row['quantity'] as int)-(row['returned_quantity'] as int);
      final take=left<available?left:available;
      if(take==0)continue;
      cost+=RetailRules.lineMinor(row['cost_minor'] as int,take);
      await tx.update('retail_batches',{'remaining_quantity':(row['remaining_quantity'] as int)+take},where:'id=?',whereArgs:[row['batch_id']]);
      await tx.update('retail_batch_sales',{'returned_quantity':(row['returned_quantity'] as int)+take},where:'sale_item_id=? AND batch_id=?',whereArgs:[saleItem,row['batch_id']]);
      await tx.insert('retail_batch_returns',{'return_id':returnId,'sale_item_id':saleItem,'batch_id':row['batch_id'],'quantity':take});
      left-=take;
    }
    if(left!=0)throw StateError('لا توجد تخصيصات دفعات كافية للمرتجع');
    return cost;
  }
  static Future<void> guardAdjustment(DatabaseExecutor tx,int product,int before,int after)async{
    if(before!=after&&await tracked(tx,product))throw StateError('المنتج يتتبع الدفعات؛ استخدم إتلاف دفعة أو شراء/مرتجع بدل تعديل الكمية المباشر');
  }
  Future<List<Map<String,Object?>>> batches(int product)async{final d=await db.database;await StoreProvider.requireManager(d);return d.query('retail_batches',where:'product_id=?',whereArgs:[product],orderBy:'expires_on,id');}
  Future<void> discard(int batch,int qty,String reason)async=>db.transaction((tx)async{
    final actor=await StoreProvider.requireManager(tx);
    final b=(await tx.query('retail_batches',where:'id=?',whereArgs:[batch])).single;
    final left=b['remaining_quantity'] as int,product=b['product_id'] as int;
    if(qty<=0||qty>left||reason.trim().isEmpty)throw ArgumentError('كمية أو سبب الإتلاف غير صالح');
    final p=(await tx.query('products',where:'id=?',whereArgs:[product])).single;
    final before=p['quantity'] as int;await verifyQuantity(tx,product,before);
    await tx.update('retail_batches',{'remaining_quantity':left-qty},where:'id=?',whereArgs:[batch]);
    await tx.update('products',{'quantity':before-qty,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[product]);
    final movement=await tx.insert('inventory_movements',{'uuid':uuid.v4(),'product_id':product,'movement_type':'ADJUSTMENT','quantity':-qty,'quantity_before':before,'quantity_after':before-qty,'reference_type':'batch_discard','reference_id':batch,'reason':reason,'created_by':actor});
    await JournalRepository.post(tx,source:'batch_discard',sourceId:movement,actor:actor,date:today(),currency:await JournalRepository.currency(tx),pairs:[JournalPair('5100:STOCK_LOSS',JournalRules.inventory,RetailRules.lineMinor(b['cost_minor'] as int,qty))]);
    await RetailRepository().audit(tx,actor,'retail_batches',batch,'discard',reason);
  });
  Future<List<Map<String,Object?>>> expiring()async{final d=await db.database;await StoreProvider.requireManager(d);return d.rawQuery("SELECT b.*,p.name FROM retail_batches b JOIN products p ON p.id=b.product_id WHERE b.remaining_quantity>0 AND b.expires_on<=? ORDER BY b.expires_on,b.id",[DateTime.now().add(const Duration(days:30)).toIso8601String().substring(0,10)]);}
}
