import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/batch_repository.dart';
import 'package:toy_store_pos/features/retail/data/journal_repository.dart';
import 'package:toy_store_pos/features/retail/domain/journal_rules.dart';
import 'package:toy_store_pos/features/retail/domain/variant_matrix.dart';

void main(){
  sqfliteFfiInit();
  late Database db;
  setUp(() async {
    db=await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('PRAGMA foreign_keys=ON');
    final sql=File('docs/schema_v4.sql').readAsStringSync();
    for(final statement in sql.split(';').map((v)=>v.trim()).where((v)=>v.isNotEmpty)){await db.execute(statement);}
    for(final statement in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8]){await db.execute(statement);}
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'u','test','synthetic','Manager','manager')");
    await db.execute("INSERT INTO products(id,uuid,name,quantity) VALUES(1,'p','Test product',0)");
    await db.execute("INSERT INTO retail_batch_products VALUES(1,'test')");
    await db.execute("INSERT INTO purchases(id,uuid,purchase_number,purchase_date,created_by) VALUES(1,'purchase','P1','2026-01-01',1)");
    await db.execute("INSERT INTO purchase_items(id,uuid,purchase_id,product_id,quantity,unit_cost,total_cost) VALUES(1,'pi1',1,1,5,2,10),(2,'pi2',1,1,8,3,24)");
    await db.execute("INSERT INTO sales(id,uuid,invoice_number,sale_date,payment_method,sold_by) VALUES(1,'s','S1','2026-01-01','cash',1)");
    await db.execute("INSERT INTO sale_items(id,uuid,sale_id,product_id,quantity,unit_price,total_price) VALUES(1,'si',1,1,6,5,30)");
  });
  tearDown(()async{await db.close();});

  Future<void> receiveLots()async{
    await db.transaction((tx)async{
      for(final id in [1,2]){
        final item=(await tx.query('purchase_items',where:'id=?',whereArgs:[id])).single;
        await BatchRepository.savePurchaseInfo(tx,id,1,{'lot_number':'LOT$id','expires_on':id==1?'2099-02-01':'2099-03-01'});
        final before=(await tx.query('products',where:'id=1')).single['quantity'] as int;
        await BatchRepository.receive(tx,item,before);
        await tx.update('products',{'quantity':before+(item['quantity'] as int)},where:'id=1');
      }
    });
  }
  test('actual V8 journal service posts balanced movement and rejects repeat atomically',()async{
    Future<void> post()=>db.transaction((tx)=>JournalRepository.post(tx,source:'sale',sourceId:1,actor:1,date:'2026-01-01',currency:'YER',pairs:JournalRules.sale('1000:CASH',3000,1300)));
    await post();
    final rows=await db.rawQuery(JournalRepository.movementsSql);
    expect(rows.fold<int>(0,(sum,r)=>sum+(r['debit_minor'] as int)),4300);
    expect(rows.fold<int>(0,(sum,r)=>sum+(r['credit_minor'] as int)),4300);
    await expectLater(post(),throwsA(isA<DatabaseException>()));
    expect((await db.query('retail_journals')).length,1);
  });
  test('actual batch service FEFO, exact cost, return, quantity guard',()async{
    await receiveLots();
    await db.transaction((tx)async{
      expect(await BatchRepository.sell(tx,1,1,6,13),1300);
      await tx.update('products',{'quantity':7},where:'id=1');
      await BatchRepository.verifyQuantity(tx,1,7);
      await tx.execute("INSERT INTO returns(id,uuid,sale_id,return_date,created_by) VALUES(1,'r',1,'2026-01-01',1)");
      expect(await BatchRepository.restore(tx,1,1,1,2,7),400);
      await tx.update('products',{'quantity':9},where:'id=1');
      await BatchRepository.verifyQuantity(tx,1,9);
    });
    final lots=await db.query('retail_batches',orderBy:'id');
    expect(lots.map((r)=>r['remaining_quantity']).toList(),[2,7]);
    await expectLater(BatchRepository.guardAdjustment(db,1,9,10),throwsStateError);
  });
  test('expired batch excluded; partial FEFO allocation rolled back',()async{
    await receiveLots();
    await db.update('retail_batches',{'expires_on':'2000-01-01'},where:'purchase_item_id=2');
    await expectLater(db.transaction((tx)=>BatchRepository.sell(tx,1,1,6,13)),throwsStateError);
    expect((await db.query('retail_batch_sales')).length,0);
    expect((await db.query('retail_batches',orderBy:'id')).map((r)=>r['remaining_quantity']).toList(),[5,8]);
  });
  test('variant matrix canonical order and bounded generation',(){
    final a=VariantMatrix.generate('Size=40,41,42,43;Color=Black,White,Red');
    expect(a.length,12);expect(a.toSet().length,12);
    expect(VariantMatrix.generate('Color=Red,White,Black;Size=43,40,42,41'),a);
    expect(()=>VariantMatrix.generate('Size=40;Size=41'),throwsFormatException);
  });
}
