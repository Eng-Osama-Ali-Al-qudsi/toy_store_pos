import 'package:sqflite/sqflite.dart';
import 'journal_repository.dart';
import '../domain/journal_rules.dart';
import '../domain/retail_rules.dart';
import 'batch_repository.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import 'retail_repository.dart';

/// Uses the original inventory_counts and inventory_count_items tables.
class InventoryCountRepository {
  final db=DatabaseHelper.instance;
  final repo=RetailRepository();
  static const uuid=Uuid();
  Future<List<Map<String,Object?>>> counts() async {
    final d=await db.database;await StoreProvider.requireManager(d);
    return d.query('inventory_counts',orderBy:'id DESC',limit:200);
  }
  Future<int> start({int? categoryId,required String notes}) async=>db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    final products=await tx.query('products',where:categoryId==null?'is_active=1':'is_active=1 AND category_id=?',whereArgs:categoryId==null?null:[categoryId]);
    if(products.isEmpty)throw StateError('لا توجد منتجات للجرد');
    final id=await tx.insert('inventory_counts',{'uuid':uuid.v4(),'count_date':DateTime.now().toIso8601String(),'status':'in_progress','notes':notes,'created_by':actor});
    for(final product in products){final pid=product['id'];final q=product['quantity'];final m=(await tx.rawQuery('SELECT COALESCE(MAX(id),0) AS m FROM inventory_movements WHERE product_id=?',[pid])).single['m'];await tx.insert('inventory_count_items',{'uuid':uuid.v4(),'inventory_count_id':id,'product_id':pid,'system_quantity':q,'counted_quantity':q,'difference':0,'counted':0,'movement_checkpoint':m});}
    await repo.audit(tx,actor,'inventory_counts',id,'start',notes);return id;
  });
  Future<List<Map<String,Object?>>> lines(int id) async {
    final d=await db.database;await StoreProvider.requireManager(d);
    return d.rawQuery('SELECT i.*,p.name FROM inventory_count_items i JOIN products p ON p.id=i.product_id WHERE i.inventory_count_id=? ORDER BY p.name',[id]);
  }
  Future<void> record(int id,int line,int quantity) async=>db.transaction((tx) async {
    await StoreProvider.requireManager(tx);if(quantity<0||quantity>2147483647)throw ArgumentError('كمية غير صالحة');
    if((await tx.query('inventory_counts',where:"id=? AND status='in_progress'",whereArgs:[id])).isEmpty)throw StateError('الجرد مغلق');
    final row=(await tx.query('inventory_count_items',where:'id=? AND inventory_count_id=?',whereArgs:[line,id])).single;
    await tx.update('inventory_count_items',{'counted_quantity':quantity,'difference':quantity-(row['system_quantity'] as int),'counted':1},where:'id=?',whereArgs:[line]);
  });
  Future<void> post(int id) async => db.transaction((tx) => postCount(tx, id));
  static Future<void> postCount(DatabaseExecutor tx, int id) async {
    final actor=await StoreProvider.requireManager(tx);
    if((await tx.query('inventory_counts',where:"id=? AND status='in_progress'",whereArgs:[id])).isEmpty)throw StateError('الجرد مغلق');
    final lines=await tx.query('inventory_count_items',where:'inventory_count_id=?',whereArgs:[id]);
    if(lines.isEmpty||lines.any((r)=>r['counted']!=1||r['movement_checkpoint']==null))throw StateError('أكمل العد أو ابدأ جلسة جديدة للجرد القديم');
    final pairs=<JournalPair>[];
    for(final line in lines){
      final pid=line['product_id'];final before=line['system_quantity'] as int;final after=line['counted_quantity'] as int;
      final p=(await tx.query('products',where:'id=? AND is_active=1',whereArgs:[pid])).single;
      final m=(await tx.rawQuery('SELECT COALESCE(MAX(id),0) AS m FROM inventory_movements WHERE product_id=?',[pid])).single['m'];
      if(p['quantity']!=before||m!=line['movement_checkpoint'])throw StateError('تغير مخزون ${p['name']} أثناء الجرد؛ ألغ الجلسة وابدأ من جديد');
      if(before==after)continue;
      await BatchRepository.guardAdjustment(tx,pid as int,before,after);
      final value=RetailRules.lineMinor(RetailRules.minor(p['purchase_price'] as num),(after-before).abs());
      if(value>0) pairs.add(after>before?JournalPair(JournalRules.inventory,JournalRules.stockGain,value):JournalPair(JournalRules.stockLoss,JournalRules.inventory,value));
      await tx.update('products',{'quantity':after,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[pid]);
      await tx.insert('inventory_movements',{'uuid':uuid.v4(),'product_id':pid,'movement_type':'ADJUSTMENT','quantity':after-before,'quantity_before':before,'quantity_after':after,'reference_type':'inventory_count','reference_id':id,'reason':'تسوية جرد','created_by':actor});
    }
    await JournalRepository.post(tx,source:'inventory_count',sourceId:id,actor:actor,date:DateTime.now().toIso8601String().substring(0,10),currency:await JournalRepository.currency(tx),pairs:pairs);
    await tx.update('inventory_counts',{'status':'completed'},where:'id=?',whereArgs:[id]);
    await RetailRepository().audit(tx,actor,'inventory_counts',id,'post','Stock count posted');
  }
  Future<void> cancel(int id) async=>db.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    if(await tx.update('inventory_counts',{'status':'cancelled'},where:"id=? AND status='in_progress'",whereArgs:[id])!=1)throw StateError('الجرد مغلق');
    await repo.audit(tx,actor,'inventory_counts',id,'cancel','Count cancelled without stock changes');
  });
}
