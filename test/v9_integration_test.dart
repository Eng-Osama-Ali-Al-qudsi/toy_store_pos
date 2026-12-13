import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/backup_repository.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/journal_repository.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_repository.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/retail_repository.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/features/retail/domain/backup_cipher.dart';
import 'package:toy_store_pos/features/retail/domain/journal_rules.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/supplier_repository.dart';
import 'package:toy_store_pos/modules/manager/data/models/supplier_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Database db;
  late Directory root;
  late RetailBackupRepository backups;
  const password='synthetic-backup-password';
  void login(String uuid) => FlutterSecureStorage.setMockInitialValues({
    'session_token':uuid,'session_expires_at':'${DateTime.now().add(const Duration(hours:1)).millisecondsSinceEpoch}',
  });
  setUp(() async {
    login('manager');
    root=await Directory.systemTemp.createTemp('retail_v9_test_');
    db=await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('PRAGMA foreign_keys=ON');
    for(final s in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s)=>s.trim()).where((s)=>s.isNotEmpty)) { await db.execute(s); }
    for(final s in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8,...retailSchemaV9]) { await db.execute(s); }
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager','m','test','Manager','manager'),(2,'worker','w','test','Worker','worker')");
    await db.execute("INSERT INTO suppliers(id,uuid,name,balance,total_debt) VALUES(1,'supplier','Supplier',100,100)");
    await db.execute("INSERT INTO products(id,uuid,name,quantity,purchase_price,sale_price) VALUES(1,'p1','Product',10,10,20),(2,'p2','Variant',3,10,20),(3,'p3','Variant2',5,10,20)");
    await db.execute("INSERT INTO retail_variants VALUES(2,1,'Color=Blue'),(3,1,'Color=Red')");
    await db.execute("INSERT INTO purchases(id,uuid,purchase_number,purchase_date,created_by,supplier_id,total_amount,remaining_amount,payment_type,status) VALUES(1,'p','P1','2026-01-01',1,1,100,100,'credit','received')");
    await db.execute("INSERT INTO purchase_items(id,uuid,purchase_id,product_id,quantity,unit_cost,total_cost) VALUES(1,'pi',1,1,10,10,100)");
    await db.execute("INSERT INTO supplier_debts(id,uuid,supplier_id,purchase_id,amount,remaining_amount) VALUES(1,'debt',1,1,100,100)");
    await db.execute("INSERT INTO retail_money_purchases VALUES(1,10000,'YER',1)");
    await db.transaction((tx)=>JournalRepository.post(tx,source:'purchase',sourceId:1,actor:1,date:'2026-01-01',currency:'YER',pairs:[const JournalPair('1200:INVENTORY','2000:SUPPLIER:1',10000)]));
    backups=RetailBackupRepository(database:() async=>db,documents:() async=>root);
  });
  tearDown(()async{await db.close();await root.delete(recursive:true);});
  Future<void> credit(int q,String request)=>db.transaction((tx)=>PurchaseReturnRepository.post(tx,purchaseId:1,itemId:1,quantity:q,reason:'credit fixture',requestId:request));
  Future<Object?> scalar(String table,String col,int id)async=>(await db.query(table,columns:[col],where:'id=?',whereArgs:[id])).single[col];
  test('actual credit note: stock, debt, original total and journal, idempotent retry',()async{
    await credit(3,'r1');await credit(3,'r1');
    expect(await scalar('products','quantity',1),7);
    expect(await scalar('purchases','total_amount',1),100);
    expect(await scalar('purchases','remaining_amount',1),70);
    expect(await scalar('supplier_debts','remaining_amount',1),70);
    expect(await scalar('suppliers','balance',1),70);
    expect((await db.query('retail_purchase_returns')).length,1);
    final rows=await db.rawQuery(JournalRepository.movementsSql);
    expect(rows.fold<int>(0,(n,r)=>n+(r['debit_minor'] as int)),13000);
    expect(rows.fold<int>(0,(n,r)=>n+(r['credit_minor'] as int)),13000);
    await expectLater(credit(8,'r2'),throwsStateError);
    await expectLater(credit(2,'r1'),throwsStateError);
    expect(await scalar('products','quantity',1),7);
  });
  test('actual credit note refuses worker and inconsistent debt, no stock changes',()async{
    login('worker');await expectLater(credit(1,'r1'),throwsStateError);
    login('manager');await db.update('supplier_debts',{'remaining_amount':90},where:'id=1');
    await expectLater(credit(1,'r1'),throwsStateError);
    expect(await scalar('products','quantity',1),10);
    expect(await db.query('retail_purchase_returns'),isEmpty);
  });
  test('actual tracked purchase return removes original lot, not other batches',()async{
    await db.execute("INSERT INTO retail_batch_products VALUES(1,'now')");
    await db.execute("INSERT INTO retail_batches VALUES(1,1,1,'LOT',NULL,'2099-01-01',10,10,1000)");
    await credit(4,'lot');
    expect(await scalar('retail_batches','remaining_quantity',1),6);
    expect(await scalar('products','quantity',1),6);
    expect(await scalar('suppliers','balance',1),60);
  });
  test('actual bulk price and barcode methods preserve stock and reject unauthorized access',()async{
    await db.update('products',{'barcode':'EXISTING'},where:'id=2');
    await db.transaction((tx)=>RetailRepository.updateVariantPrices(tx,1,sale:'22.50',minimum:'4'));
    await db.transaction((tx)=>RetailRepository.assignVariantBarcodes(tx,1));
    expect(await scalar('products','sale_price',1),20);
    expect(await scalar('products','sale_price',2),22.5);
    expect(await scalar('products','quantity',2),3);
    expect(await scalar('products','barcode',2),'EXISTING');
    expect(await scalar('products','barcode',3),startsWith('INT-'));
    await expectLater(RetailRepository.ensureBarcodeAvailable(db,'existing'),throwsStateError);
    login('worker');await expectLater(db.transaction((tx)=>RetailRepository.updateVariantPrices(tx,1,sale:'1')),throwsStateError);
    expect(await scalar('products','sale_price',3),22.5);
  });
  test('actual supplier contact editing preserves all financial columns',()async{
    await credit(3,'r1');
    await db.transaction((tx)=>SupplierRepository.updateContact(tx,SupplierModel(id:1,uuid:'supplier',name:'Renamed')));
    expect(await scalar('suppliers','name',1),'Renamed');
    expect(await scalar('suppliers','balance',1),70);
    expect(await scalar('suppliers','total_debt',1),70);
    login('worker');
    await expectLater(db.transaction((tx)=>SupplierRepository.updateContact(tx,SupplierModel(id:1,uuid:'supplier',name:'Denied'))),throwsStateError);
    expect(await scalar('suppliers','name',1),'Renamed');
  });
  Future<Uint8List> mutateBackup(Uint8List bytes,void Function(Map<String,dynamic>) change)async{
    final clear=await BackupCipher.decrypt(bytes,password);
    final envelope=jsonDecode(utf8.decode(clear)) as Map<String,dynamic>;
    final payload=jsonDecode(envelope['payload'] as String) as Map<String,dynamic>;
    change(payload);final body=jsonEncode(payload);
    envelope['format']='universal-retail-v${payload['version']}';
    envelope['payload']=body;envelope['sha256']=sha256.convert(utf8.encode(body)).toString();
    return BackupCipher.encrypt(utf8.encode(jsonEncode(envelope)),password);
  }
  test('actual backup repository accepts V8 schema adapter and rejects unsupported version',()async{
    final bytes=await backups.export(password);
    final old=await mutateBackup(bytes,(payload){
      payload['version']=8;
      (payload['tables'] as Map).remove('retail_purchase_returns');
      (payload['columns'] as Map).remove('retail_purchase_returns');
    });
    expect((await backups.inspect(old,password))['retail_purchase_returns'],0);
    final futureVersion=await mutateBackup(bytes,(payload)=>payload['version']=99);
    await expectLater(backups.inspect(futureVersion,password),throwsStateError);
  },timeout:const Timeout(Duration(minutes:10)));
  test('actual backup repository restores ledger, credit note, and managed logo; invalid FK rolls back',()async{
    await credit(3,'r1');
    final brand=Directory('${root.path}/store_brand');await brand.create();
    final logo=File('${brand.path}/logo.png');
    final png=base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jS9sAAAAASUVORK5CYII=');
    await logo.writeAsBytes(png);
    await db.insert('store_settings',{'key':'brand_logo','value':logo.path});
    final bytes=await backups.export(password);
    expect((await backups.inspect(bytes,password))['retail_purchase_returns'],1);
    await expectLater(backups.inspect(bytes,'wrong-password-test'),throwsStateError);
    final damaged=Uint8List.fromList(bytes);damaged[damaged.length-1]^=1;
    await expectLater(backups.inspect(damaged,password),throwsStateError);
    await db.update('products',{'quantity':1},where:'id=1');
    await backups.restore(bytes,password);
    expect(await scalar('products','quantity',1),7);
    expect(await scalar('suppliers','balance',1),70);
    final newLogo=(await db.query('store_settings',where:"key='brand_logo'")).single['value'] as String;
    expect(await File(newLogo).readAsBytes(),png);
    final corrupt=await mutateBackup(bytes,(payload){
      final tables=payload['tables'] as Map<String,dynamic>;
      (tables['retail_purchase_returns'] as List).first['actor_id']=999;
    });
    final countBefore=(await brand.list().toList()).length;
    await expectLater(backups.restore(corrupt,password),throwsA(anyOf(isA<StateError>(),isA<DatabaseException>())));
    expect((await brand.list().toList()).length,countBefore);
    expect(await scalar('products','quantity',1),7);
    expect(await scalar('suppliers','balance',1),70);
    expect((await db.rawQuery('PRAGMA foreign_key_check')),isEmpty);
  },timeout:const Timeout(Duration(minutes:10)));
}
