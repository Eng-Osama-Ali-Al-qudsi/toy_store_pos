import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/database/database_helper.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/store_provider.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/core/theme/retail_design.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/journal_repository.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/features/retail/domain/catalog_csv.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/product_repository.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Database db;
  final repo=ProductRepository(DatabaseHelper.instance);
  void login(String id)=>FlutterSecureStorage.setMockInitialValues({'session_token':id,'session_expires_at':'${DateTime.now().add(const Duration(hours:1)).millisecondsSinceEpoch}'});
  List<CatalogDraft> draft(List<List<String>> rows)=>CatalogCsv.parse(CatalogCsv.encode([CatalogCsv.columns,...rows]));
  setUp(()async{
    login('manager');
    db=await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('PRAGMA foreign_keys=ON');
    for(final sql in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s)=>s.trim()).where((s)=>s.isNotEmpty)){await db.execute(sql);}
    for(final sql in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8,...retailSchemaV9]){await db.execute(sql);}
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager','m','fixture','Manager','manager'),(2,'worker','w','fixture','Worker','worker')");
    await db.execute("INSERT INTO store_settings(key,value) VALUES('store_name','Original'),('default_currency','YER')");
    await db.execute("INSERT INTO categories(id,uuid,name) VALUES(1,'cat','General')");
  });
  tearDown(()async{await db.close();});
  test('CSV handles quoted Arabic records, mapped columns and exact decimal prices',(){
    final parsed=draft([['حقيبة, كبيرة','SKU-1','000123','1','3.25','4.50','2','نص "مقتبس"']]);
    expect(parsed.single.product.name,'حقيبة, كبيرة');
    expect(parsed.single.product.barcode,'000123');
    expect(parsed.single.product.salePrice,4.5);
    expect(parsed.single.product.quantity,0);
    expect(()=>draft([['Bag','A','','1','1.001','2','3','']]),throwsFormatException);
    expect(()=>CatalogCsv.decode('"unterminated'),throwsFormatException);
  });
  test('actual catalog transaction creates stock-zero products and rejects duplicate batch atomically',()async{
    final rows=draft([['Bag','A','00001','1','1','2','5',''],['Shoes','B','00002','1','2','3','5','']]);
    expect(await db.transaction((tx)=>repo.importCatalogInTransaction(tx,rows)),2);
    expect((await db.query('products')).map((r)=>r['quantity']),[0,0]);
    final duplicates=draft([['New','C','00003','1','1','2','5',''],['Duplicate','D','00001','1','1','2','5','']]);
    await expectLater(db.transaction((tx)=>repo.importCatalogInTransaction(tx,duplicates)),throwsFormatException);
    expect((await db.query('products')).length,2);
    expect(await db.query('inventory_movements'),isEmpty);
    expect(await db.rawQuery('PRAGMA foreign_key_check'),isEmpty);
  });
  test('actual catalog rejects worker and required field omission',()async{
    final rows=draft([['Bag','A','00001','1','1','2','5','']]);
    login('worker');
    await expectLater(db.transaction((tx)=>repo.importCatalogInTransaction(tx,rows)),throwsStateError);
    login('manager');
    await db.execute("INSERT INTO retail_fields(id,name,kind,options,required,active,position) VALUES(1,'Color','text','[]',1,1,0)");
    await expectLater(db.transaction((tx)=>repo.importCatalogInTransaction(tx,rows)),throwsFormatException);
    final withField=CatalogCsv.parse(CatalogCsv.encode([[...CatalogCsv.columns,'field_1'],['Bag','A','00001','1','1','2','5','','Blue']]));
    await db.transaction((tx)=>repo.importCatalogInTransaction(tx,withField));
    expect((await db.query('retail_field_values')).single['value'],'Blue');
  });
  test('actual display save changes no business identity, preserves required routes and restores settings',()async{
    const p=StoreProfile(name:'Do not overwrite',hiddenMenu:'attendance,settings,cashbox',hiddenMetrics:'profit',dashboardOrder:'inventory,inventory,bad',defaultPeriod:30,showTrend:false);
    await db.transaction((tx)=>StoreProvider.writeDisplayPreferences(tx,p));
    final values={for(final row in await db.query('store_settings'))row['key'] as String:row['value'] as String};
    final restored=StoreProfile.fromSettings(values);
    expect(restored.name,'Original');
    expect(values['default_currency'],'YER');
    expect(restored.visibleMenu,containsAll(['settings','cashbox']));
    expect(restored.visibleMenu,isNot(contains('attendance')));
    expect(restored.visibleMetrics.first,'inventory');
    expect(restored.visibleMetrics,isNot(contains('profit')));
    expect(restored.defaultPeriod,30);
    expect(restored.showTrend,isFalse);
    login('worker');
    await expectLater(db.transaction((tx)=>StoreProvider.writeDisplayPreferences(tx,p)),throwsStateError);
  });
  test('trial movement SQL groups currencies and dates, responsive grid has safe minimum',()async{
    await db.execute("INSERT INTO retail_journals VALUES(1,'sale',1,'YER',2,1,'2026-01-02','now')");
    await db.execute("INSERT INTO retail_journal_pairs VALUES(1,1,'1000:CASH','4000:SALES',1250)");
    final rows=await db.rawQuery(JournalRepository.trialMovementSql,['2026-01-02','2026-01-02','2026-01-02','2026-01-02']);
    expect(rows.length,2);
    expect(rows.fold<int>(0,(sum,r)=>sum+(r['net_debit_minor'] as int)),1250);
    expect(rows.fold<int>(0,(sum,r)=>sum+(r['net_credit_minor'] as int)),1250);
    expect(RetailDesign.gridColumns(280),1);
    expect(RetailDesign.gridColumns(1100),4);
  });
}
