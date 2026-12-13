import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/features/retail/data/backup_repository.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/credit_repository.dart';
import 'package:toy_store_pos/features/retail/data/credit_schema.dart';
import 'package:toy_store_pos/features/retail/data/journal_repository.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/refund_repository.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_item_model.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_model.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/sale_repository.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/customer_repository.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Database db;
  void login(String token)=>FlutterSecureStorage.setMockInitialValues({'session_token':token,'session_expires_at':'${DateTime.now().add(const Duration(hours:1)).millisecondsSinceEpoch}'});
  setUp(()async{
    login('manager');
    db=await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('PRAGMA foreign_keys=ON');
    for(final sql in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s)=>s.trim()).where((s)=>s.isNotEmpty)){await db.execute(sql);}
    for(final sql in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8,...retailSchemaV9,...retailSchemaV10]){await db.execute(sql);}
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager','m','test','Manager','manager'),(2,'worker','w','test','Worker','worker')");
    await db.execute("INSERT INTO customers(id,uuid,full_name) VALUES(1,'c1','Customer')");
    await db.execute("INSERT INTO products(id,uuid,name,quantity,purchase_price,sale_price) VALUES(1,'p1','Product',10,6000,10000)");
    await db.execute("INSERT INTO wallets(id,uuid,name,created_by) VALUES(1,'w1','Wallet',1)");
    await db.transaction((tx)=>CreditRepository.postLimit(tx,1,10000000));
  });
  tearDown(()async{await db.close();});
  CreditTerms terms({int cash=3000000,int wallet=0})=>CreditTerms(customerId:1,cashMinor:cash,walletMinor:wallet,walletId:wallet>0?1:null,dueDate:DateTime.now().add(const Duration(days:30)).toIso8601String().substring(0,10));
  Future<int> sell({int cash=3000000,int wallet=0,int actor=1,String token='manager'})=>db.transaction((tx)=>SaleRepository.postSale(tx,sale:SaleModel(uuid:'sale',invoiceNumber:'INV-CREDIT',saleDate:DateTime.now(),subtotal:100000,totalAmount:100000,paymentMethod:'mixed',paymentStatus:cash+wallet==0?'pending':'partial',soldBy:actor,customerId:1),saleItems:[SaleItemModel(uuid:'line',saleId:0,productId:1,quantity:10,unitPrice:10000,totalPrice:100000)],sessionUuid:token,walletId:wallet>0?1:null,credit:terms(cash:cash,wallet:wallet)));
  Future<int> collect(int sale,int amount,String key,{int? wallet})=>db.transaction((tx)=>CreditRepository.postCollection(tx,sale,key,amount,walletId:wallet));
  Future<num> scalar(String sql)async=>(await db.rawQuery(sql)).single.values.single as num;
  Future<num> cash()=>scalar("SELECT COALESCE(SUM(CASE WHEN transaction_type IN ('SALE','DEPOSIT','RETURN') THEN amount ELSE -amount END),0) FROM cashbox_transactions");
  Future<int> refund(int sale,int q,String key)async{
    final line=(await db.query('sale_items')).single['id'] as int;
    return db.transaction((tx)=>RefundRepository.postRefund(tx,saleId:sale,requestId:key,quantities:{line:q},reason:'fixture'));
  }
  Future<void> check(int remaining)async{
    final terms=(await db.rawQuery(CreditRepository.balanceSql)).single;
    expect(terms['remaining_minor'],remaining);
    expect(await scalar('SELECT total_debt FROM customers'),remaining/100);
    await CreditRepository.verifyBalances(db);
    final ledger=await db.rawQuery(JournalRepository.movementsSql);
    expect(ledger.fold<int>(0,(n,r)=>n+(r['debit_minor'] as int)),ledger.fold<int>(0,(n,r)=>n+(r['credit_minor'] as int)));
    expect(await db.rawQuery('PRAGMA foreign_key_check'),isEmpty);
  }
  test('100000 sale / 30000 deposit / 20000 receipt / 50000 debt, retry and overpayment',()async{
    final sale=await sell();
    expect(await sell(),sale);
    expect(await cash(),30000);
    await check(7000000);
    await expectLater(db.transaction((tx)=>CustomerRepository.postDeactivate(tx,1)),throwsStateError);
    final id=await collect(sale,2000000,'receipt');
    expect(await collect(sale,2000000,'receipt'),id);
    await expectLater(collect(sale,2000001,'receipt'),throwsStateError);
    await expectLater(collect(sale,5000001,'overpay'),throwsStateError);
    await check(5000000);
    expect(await cash(),50000);
    expect(await scalar('SELECT quantity FROM products'),0);
    expect(await scalar('SELECT COUNT(*) FROM sales'),1);
    expect(await scalar('SELECT COUNT(*) FROM retail_credit_receipts'),1);
    expect(await sell(),sale);
    await refund(sale,2,'r1');
    await check(3000000);
    expect(await cash(),50000);
    final r=await refund(sale,8,'r2');
    expect(await refund(sale,8,'r2'),r);
    await check(0);
    expect(await cash(),0);
    expect(await scalar('SELECT quantity FROM products'),10);
    expect(await scalar('SELECT total_purchases FROM customers'),0);
  });
  test('pure credit, wallet collection, return reverses receivable and wallet',()async{
    final sale=await sell(cash:0);
    expect(await cash(),0);
    await collect(sale,3000000,'wallet',wallet:1);
    await check(7000000);
    await refund(sale,10,'return');
    await check(0);
    expect(await scalar('SELECT current_balance FROM wallets'),0);
    expect(await scalar('SELECT quantity FROM products'),10);
  });
  test('credit limit and role denial leave original stock and accounts intact',()async{
    await db.transaction((tx)=>CreditRepository.postLimit(tx,1,6000000));
    await expectLater(sell(),throwsStateError);
    login('worker');
    await expectLater(sell(actor:2,token:'worker'),throwsStateError);
    await expectLater(db.transaction((tx)=>CreditRepository.postLimit(tx,1,10000000)),throwsStateError);
    expect(await scalar('SELECT quantity FROM products'),10);
    expect(await scalar('SELECT COUNT(*) FROM sales'),0);
    expect(await scalar('SELECT COUNT(*) FROM retail_journals'),0);
  });
  test('V10 backup restores exact receivable, receipt, and journal',()async{
    final root=await Directory.systemTemp.createTemp('retail-v10-');
    try {
      final sale=await sell();
      await collect(sale,2000000,'receipt');
      final backups=RetailBackupRepository(database:()async=>db,documents:()async=>root);
      const password='v10-credit-backup-test';
      final bytes=await backups.export(password);
      expect((await backups.inspect(bytes,password))['retail_credit_receipts'],1);
      await collect(sale,1000000,'another');
      await check(4000000);
      await backups.restore(bytes,password);
      await check(5000000);
      expect(await cash(),50000);
      expect(await scalar('SELECT COUNT(*) FROM retail_credit_receipts'),1);
    }finally{await root.delete(recursive:true);}
  },timeout:const Timeout(Duration(minutes:10)));
  test('receipt message persisted in profile without affecting money or other settings',(){
    const profile=StoreProfile(receiptFooter:'شكراً لثقتكم');
    expect(StoreProfile.fromSettings(profile.toSettings()).receiptFooter,profile.receiptFooter);
    expect(profile.validate(),isNull);
    expect(StoreProfile(receiptFooter:List.filled(161,'x').join()).validate(),isNotNull);
    expect(StoreProfile.fromSettings(const {}).receiptFooter,StoreProfile.defaultReceiptFooter);
  });
  test('insufficient cash for credit refund rolls back debt and inventory',()async{
    final sale=await sell();
    await collect(sale,2000000,'receipt');
    await db.execute("INSERT INTO cashbox_transactions(uuid,transaction_type,amount,balance_before,balance_after,created_by) VALUES('out','WITHDRAWAL',50000,50000,0,1)");
    await expectLater(refund(sale,10,'r1'),throwsStateError);
    await check(5000000);
    expect(await scalar('SELECT quantity FROM products'),0);
    expect(await scalar('SELECT COUNT(*) FROM returns'),0);
    expect(await cash(),0);
  });
}
