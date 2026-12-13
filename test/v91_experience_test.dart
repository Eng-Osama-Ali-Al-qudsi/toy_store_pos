import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/app.dart';
import 'package:toy_store_pos/core/auth/session_manager.dart';
import 'package:toy_store_pos/core/rbac/permission.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/core/store/receipt_schema.dart';
import 'package:toy_store_pos/core/theme/retail_design.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/credit_schema.dart';
import 'package:toy_store_pos/features/retail/data/credit_repository.dart';
import 'package:toy_store_pos/features/retail/data/retail_repository.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_model.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_item_model.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/attendance_repository.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/sale_repository.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  void login(int actor, String account, String session) {
    FlutterSecureStorage.setMockInitialValues({
      'session_token': account,
      'session_expires_at': '${DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch}',
      'retail_audit_session': jsonEncode({'actor': actor, 'account': account, 'session': session}),
    });
  }
  Future<Database> fixture() async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(() async { await db.close(); });
    await db.execute('PRAGMA foreign_keys=ON');
    for (final sql in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s)=>s.trim()).where((s)=>s.isNotEmpty)) { await db.execute(sql); }
    for (final sql in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8,...retailSchemaV9,...retailSchemaV10,...receiptSchemaV11]) { await db.execute(sql); }
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager','m','test','Manager','manager'),(2,'worker','w','test','Worker','worker'),(3,'worker2','w2','test','Worker 2','worker')");
    return db;
  }
  test('safe font scaling preserves unspecified sizes and supports all requested scales', () {
    for (final factor in [.85,.9,1.0,1.1,1.2]) {
      expect(RetailDesign.scaleStyle(const TextStyle(color:Colors.black),factor,'Cairo')!.fontSize,isNull);
      expect(RetailDesign.scaleStyle(const TextStyle(fontSize:20),factor,'Cairo')!.fontSize,closeTo(20*factor,.0001));
      for(final hex in ['FFFFFF','000000','243B55','16A34A','FFFF00','F57C00','777777']) {
        final p=StoreProfile(primaryHex:hex,adaptiveContrast:true,fontPercent:(factor*100).round());
        expect(()=>ToyStoreApp.buildLightTheme(p),returnsNormally);
        expect(()=>ToyStoreApp.buildDarkTheme(p),returnsNormally);
      }
    }
  });
  testWidgets('actual app themes render chip labels with matching contrast in both modes', (tester) async {
    for(final hex in ['FFFFFF','000000','243B55','F57C00','FFFF00']) {
      final p=StoreProfile(primaryHex:hex,adaptiveContrast:true,fontPercent:120);
      for(final theme in [ToyStoreApp.buildLightTheme(p),ToyStoreApp.buildDarkTheme(p)]) {
        await tester.pumpWidget(MaterialApp(theme:theme,home:Scaffold(body:Wrap(children:[
          ChoiceChip(label:const Text('Today'),selected:true,onSelected:(_){}),
          ChoiceChip(label:const Text('7 days'),selected:false,onSelected:(_){}),
          const ChoiceChip(label:Text('Disabled'),selected:false),
          ActionChip(label:const Text('Preview'),onPressed:(){}),
        ]))));
        await tester.pumpAndSettle();
        for(final label in ['Today','7 days','Disabled','Preview']) {
          final finder=find.byWidgetPredicate((w)=>w is RichText&&w.text.toPlainText()==label);
          expect(finder,findsOneWidget);
          final ink=tester.widget<RichText>(finder).text.style?.color;
          expect(ink,isNotNull);
          final states=<WidgetState>{if(label=='Today')WidgetState.selected,if(label=='Disabled')WidgetState.disabled};
          final fill=theme.chipTheme.color!.resolve(states)!;
          // Disabled controls are still required to be discernible, but WCAG text minimum excludes disabled controls.
          expect(RetailDesign.contrast(ink!,fill),greaterThanOrEqualTo(label=='Disabled'?1.2:4.5));
        }
        expect(tester.takeException(),isNull);
      }
    }
  });
  test('two work sessions in one day, open duplication and cross-user rejection', () async {
    final db=await fixture();
    login(2,'worker','session-A');
    final day=DateTime(2026,1,1);
    final first=await db.transaction((tx)=>AttendanceRepository.postCheckIn(tx,2,day.add(const Duration(hours:8))));
    expect(await db.transaction((tx)=>AttendanceRepository.postCheckIn(tx,2,day.add(const Duration(hours:9)))),-2);
    login(3,'worker2','session-B');
    expect(await db.transaction((tx)=>AttendanceRepository.postCheckOut(tx,first,day.add(const Duration(hours:12)))),-1);
    login(2,'worker','session-C');
    expect(await db.transaction((tx)=>AttendanceRepository.postCheckOut(tx,first,day.add(const Duration(hours:12)))),1);
    final second=await db.transaction((tx)=>AttendanceRepository.postCheckIn(tx,2,day.add(const Duration(hours:16))));
    expect(await db.transaction((tx)=>AttendanceRepository.postCheckOut(tx,second,day.add(const Duration(hours:21)))),1);
    final records=await db.query('attendance',orderBy:'id');
    expect(records.map((r)=>r['work_hours']),[4.0,5.0]);
    expect(records.fold<num>(0,(n,r)=>n+(r['work_hours'] as num)),9);
    expect((await db.query('audit_logs',where:"action='check_in'",orderBy:'id')).map((r)=>r['device_info']),['session:session-A','session:session-C']);
    expect(await SessionManager.instance.auditSessionId(3),isNull);
    expect(await db.rawQuery('PRAGMA foreign_key_check'),isEmpty);
  });
  test('delegated worker credit 10000 / 3000 / 2000, original actor and permission rejection', () async {
    final db=await fixture();
    await db.execute("INSERT INTO customers(id,uuid,full_name) VALUES(1,'c','Customer')");
    await db.execute("INSERT INTO products(id,uuid,name,quantity,purchase_price,sale_price) VALUES(1,'p','Product',5,6000,10000)");
    login(1,'manager','manager-session');
    await db.transaction((tx)=>CreditRepository.postLimit(tx,1,1000000));
    login(2,'worker','worker-session');
    final terms=CreditTerms(customerId:1,cashMinor:300000,dueDate:DateTime.now().add(const Duration(days:30)).toIso8601String().substring(0,10));
    Future<int> sell()=>db.transaction((tx)=>SaleRepository.postSale(tx,sale:SaleModel(uuid:'v91-sale',invoiceNumber:'V91-1',saleDate:DateTime.now(),subtotal:10000,totalAmount:10000,paymentMethod:'mixed',paymentStatus:'partial',soldBy:2,customerId:1),saleItems:[SaleItemModel(uuid:'v91-line',saleId:0,productId:1,quantity:1,unitPrice:10000,totalPrice:10000)],sessionUuid:'worker',credit:terms));
    await expectLater(sell(),throwsStateError);
    for(final p in [Permission.viewCustomers,Permission.createCreditSale]) {await db.insert('user_permissions',{'user_id':2,'permission':p.value,'granted':1});}
    final id=await sell();expect(await sell(),id);
    expect((await db.rawQuery(CreditRepository.balanceSql)).single['remaining_minor'],700000);
    Future<int> collect()=>db.transaction((tx)=>CreditRepository.postCollection(tx,id,'v91-receipt',200000));
    await expectLater(collect(),throwsStateError);
    await db.insert('user_permissions',{'user_id':2,'permission':Permission.collectCustomerDebt.value,'granted':1});
    final receipt=await collect();expect(await collect(),receipt);
    expect((await db.rawQuery(CreditRepository.balanceSql)).single['remaining_minor'],500000);
    expect((await db.query('products')).single['quantity'],4);
    expect((await db.query('sales')).single['sold_by'],2);
    expect((await db.query('audit_logs',where:"entity_type='sales' AND action='create'")).single['device_info'],'session:worker-session');
    await CreditRepository.verifyBalances(db);
    login(3,'worker2','other-session');
    await expectLater(collect(),throwsStateError);
    expect(await RetailRepository.allowed(db,Permission.viewCustomers),isFalse);
    login(1,'manager','manager-session2');
    final summary=await UserRepository.activity(db);
    expect(summary.singleWhere((r)=>r['id']==2)['sales'],10000);
    expect(summary.singleWhere((r)=>r['id']==3)['sales'],0);
    expect((await db.rawQuery("SELECT SUM(amount) AS n FROM cashbox_transactions WHERE transaction_type IN ('SALE','DEPOSIT')")).single['n'],5000);
  });
}
