import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/features/retail/data/inventory_count_repository.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/journal_repository.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/refund_repository.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/features/retail/domain/invoice_rules.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_item_model.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_model.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/sale_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Database db;
  void login(String uuid) => FlutterSecureStorage.setMockInitialValues({
    'session_token': uuid,
    'session_expires_at': '${DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch}',
  });
  setUp(() async {
    login('manager');
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('PRAGMA foreign_keys=ON');
    for (final s in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
      await db.execute(s);
    }
    for (final s in [...storeSchemaV5, ...retailSchemaV6, ...retailSchemaV7, ...retailSchemaV8, ...retailSchemaV9]) {
      await db.execute(s);
    }
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager','m','test','Manager','manager'),(2,'worker','w','test','Worker','worker')");
    await db.execute("INSERT INTO products(id,uuid,name,quantity,purchase_price,sale_price) VALUES(1,'p1','Product',10,4,10)");
    await db.execute("INSERT INTO wallets(id,uuid,name,created_by) VALUES(1,'w1','Wallet',1)");
  });
  tearDown(() async { await db.close(); });
  SaleModel invoice({int actor = 1}) => SaleModel(uuid: 'sale-1', invoiceNumber: 'INV-20261213-0001', saleDate: DateTime(2026, 12, 13), subtotal: 30, discount: 3, taxAmount: 2.7, totalAmount: 29.7, paymentMethod: 'mixed', soldBy: actor);
  SaleItemModel line() => SaleItemModel(uuid: 'line-1', saleId: 0, productId: 1, quantity: 3, unitPrice: 10, discount: 3, taxAmount: 2.7, totalPrice: 29.7);
  Future<int> sell({int actor = 1, String token = 'manager', int cash = 1000}) => db.transaction((tx) => SaleRepository.postSale(tx, sale: invoice(actor: actor), saleItems: [line()], sessionUuid: token, walletId: 1, cashMinor: cash));
  Future<int> refund(int saleId, int lineId, int q, String key) => db.transaction((tx) => RefundRepository.postRefund(tx, saleId: saleId, requestId: key, quantities: {lineId: q}, reason: 'fixture'));
  Future<num> value(String sql) async => (await db.rawQuery(sql)).single.values.single as num;
  Future<num> cash() => value("SELECT COALESCE(SUM(CASE WHEN transaction_type IN ('SALE','DEPOSIT','RETURN') THEN amount ELSE -amount END),0) FROM cashbox_transactions");
  Future<num> wallet() => value('SELECT current_balance FROM wallets WHERE id=1');
  Future<num> stock() => value('SELECT quantity FROM products WHERE id=1');

  test('integer discount, exclusive tax and cumulative rounding are exact', () {
    expect(InvoiceRules.percentage(105, '10'), 11);
    final lines = InvoiceRules.allocate([101, 202], 1, 5);
    expect(lines.map((l) => l.discount).reduce((a,b) => a+b), 1);
    expect(lines.map((l) => l.tax).reduce((a,b) => a+b), 5);
    expect(lines.map((l) => l.total).reduce((a,b) => a+b), 307);
    expect([for (var i=0;i<3;i++) InvoiceRules.portion(101,i,1,3)].reduce((a,b)=>a+b),101);
    expect(() => InvoiceRules.allocate([100],101,0),throwsArgumentError);
  });
  test('actual checkout and partial returns balance both tenders and inventory', () async {
    final id = await sell();
    expect(await sell(), id);
    await expectLater(sell(cash: 2000), throwsStateError);
    expect(await stock(), 7);
    expect(await cash(), closeTo(10, 1e-8));
    expect(await wallet(), closeTo(19.7, 1e-8));
    expect(await value('SELECT count(*) FROM payments'), 2);
    final item = (await db.query('sale_items')).single['id'] as int;
    final first = await refund(id,item,1,'r1');
    expect(await refund(id,item,1,'r1'), first);
    expect(await stock(), 8);
    expect(await cash(), closeTo(6.67, 1e-8));
    expect(await wallet(), closeTo(13.13, 1e-8));
    final date = DateTime.now().toIso8601String().substring(0,10);
    final activity = (await db.rawQuery(JournalRepository.periodSql,[date,date,date,date])).single;
    expect(activity['sales_minor'],2700);
    expect(activity['returns_minor'],900);
    expect(activity['tax_minor'],180);
    expect(activity['cost_minor'],800);
    await refund(id,item,2,'r2');
    expect(await stock(), 10);
    expect(await cash(), closeTo(0, 1e-8));
    expect(await wallet(), closeTo(0, 1e-8));
    expect(await value('SELECT SUM(amount_minor) FROM retail_refunds'),2970);
    final movements = await db.rawQuery(JournalRepository.movementsSql);
    expect(movements.fold<int>(0,(sum,r)=>sum+(r['debit_minor'] as int)),movements.fold<int>(0,(sum,r)=>sum+(r['credit_minor'] as int)));
    expect(await db.rawQuery('PRAGMA foreign_key_check'),isEmpty);
  });
  test('actual refund rollback on insufficient wallet funds preserves cash and stock', () async {
    final id = await sell();
    final item = (await db.query('sale_items')).single['id'] as int;
    await db.update('wallets',{'current_balance':0},where:'id=1');
    await expectLater(refund(id,item,1,'r1'),throwsStateError);
    expect(await stock(),7);
    expect(await cash(),closeTo(10,1e-8));
    expect(await value('SELECT count(*) FROM returns'),0);
    expect(await value('SELECT count(*) FROM retail_journals'),1);
  });
  test('actual checkout denies unauthorized adjustment and rolls back oversell', () async {
    login('worker');
    await expectLater(sell(actor:2,token:'worker'),throwsStateError);
    login('manager');
    await db.update('products',{'quantity':2},where:'id=1');
    await expectLater(sell(),throwsException);
    expect(await stock(),2);
    expect(await value('SELECT count(*) FROM sales'),0);
    expect(await value('SELECT count(*) FROM payments'),0);
    expect(await value('SELECT count(*) FROM retail_journals'),0);
  });
  test('actual inventory count posts adjustment and journal atomically', () async {
    await db.execute("INSERT INTO inventory_counts(id,uuid,count_date,created_by,status) VALUES(1,'count','2026-12-13',1,'in_progress')");
    await db.execute("INSERT INTO inventory_count_items(uuid,inventory_count_id,product_id,system_quantity,counted_quantity,difference,counted,movement_checkpoint) VALUES('count-line',1,1,10,8,-2,1,0)");
    await db.transaction((tx)=>InventoryCountRepository.postCount(tx,1));
    expect(await stock(),8);
    expect(await value("SELECT amount_minor FROM retail_journal_pairs WHERE debit_account='5100:STOCK_LOSS'"),800);
    await expectLater(db.transaction((tx)=>InventoryCountRepository.postCount(tx,1)),throwsStateError);
    expect(await stock(),8);
    expect(await value('SELECT count(*) FROM retail_journals'),1);
  });
  test('menu order persists, rejects unknown and duplicate keys, preserves all modules', () {
    const profile = StoreProfile(menuOrder:'reports,reports,unknown,purchases');
    final restored=StoreProfile.fromSettings(profile.toSettings());
    expect(restored.orderedMenu.take(2),['reports','purchases']);
    expect(restored.orderedMenu.length,StoreProfile.menuKeys.length);
    expect(restored.orderedMenu.toSet(),StoreProfile.menuKeys.toSet());
  });
}
