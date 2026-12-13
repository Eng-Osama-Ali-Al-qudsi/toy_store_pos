import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/store/receipt_presentation.dart';
import 'package:toy_store_pos/core/store/receipt_schema.dart';
import 'package:toy_store_pos/core/store/setup_draft.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/core/theme/retail_design.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/backup_repository.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/credit_schema.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_item_model.dart';
import 'package:toy_store_pos/modules/manager/data/models/sale_model.dart';
import 'package:toy_store_pos/modules/manager/data/repositories/sale_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('adaptive contrast accepts light and dark brands while preserving legacy protection', () {
    expect(const StoreProfile(primaryHex: 'FFFFFF').validate(), isNotNull);
    for (final hex in ['FFFFFF', '000000', '777777', 'E0F2F1', '243B55']) {
      final profile = StoreProfile(primaryHex: hex, adaptiveContrast: true);
      expect(profile.validate(), isNull);
      expect(StoreProfile.fromSettings(profile.toSettings()).brandPrimary, profile.brandPrimary);
      expect(RetailDesign.contrast(profile.brandPrimary, RetailDesign.inkOn(profile.brandPrimary)), greaterThanOrEqualTo(4.5));
      expect(RetailDesign.contrast(profile.primary, Colors.white), greaterThanOrEqualTo(4.5));
      for (final surface in [Colors.white, const Color(0xFF1E1E1E)]) {
        expect(RetailDesign.contrast(RetailDesign.readableOn(profile.primary, surface), surface), greaterThanOrEqualTo(4.5));
      }
    }
  });
  test('receipt presentation settings round trip and older documents do not invent metadata', () {
    const profile = StoreProfile(receiptFooter: 'Footer', receiptTerms: 'Terms', receiptTemplate: 'compact');
    final restored = StoreProfile.fromSettings(profile.toSettings());
    expect(restored.receiptTerms, 'Terms');
    expect(restored.receiptTemplate, 'compact');
    final snapshot = ReceiptPresentation.fromSale(ReceiptPresentation.values(restored.toSettings()));
    expect(snapshot.footer, 'Footer');
    expect(snapshot.headingSize, 12);
    expect(snapshot.historicalUnknown, isFalse);
    expect(ReceiptPresentation.fromSale({}).historicalUnknown, isTrue);
    expect(ReceiptPresentation.fromSale({}).footer, isEmpty);
    expect(const StoreProfile(receiptTemplate: 'unsupported').validate(), isNotNull);
  });
  test('setup checkpoint preserves appearance without credential persistence', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const draft = SetupDraft();
    await draft.save({'page':'3','adaptive':'1','fontPercent':'120','password':'forbidden'});
    expect(await draft.load(), {'page':'3','adaptive':'1','fontPercent':'120'});
    await draft.clear();
  });
  testWidgets('status and bounded forms render on narrow and wide screens with large system text', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [const Size(320, 500), const Size(1100, 700)]) {
      tester.view.physicalSize = size;
      for (final theme in [ThemeData.light(), ThemeData.dark()]) {
        await tester.pumpWidget(MaterialApp(theme: theme, builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.8)), child: child!), home: const Scaffold(body: RetailStatus.empty(message: 'No matching rows'))));
        await tester.pumpAndSettle();
        expect(find.text('No data'), findsOneWidget);
        expect(find.text('No matching rows'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(MaterialApp(theme: theme, home: const Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: RetailFormScroll(child: TextField())))));
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(TextField)).width, lessThanOrEqualTo(760));
        expect(tester.takeException(), isNull);
      }
    }
  });
  test('actual sale transaction freezes presentation, idempotent retry and V11 backup restore', () async {
    FlutterSecureStorage.setMockInitialValues({'session_token':'manager','session_expires_at':'${DateTime.now().add(const Duration(hours:1)).millisecondsSinceEpoch}'});
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    final root = await Directory.systemTemp.createTemp('retail-v11-');
    addTearDown(() async {await db.close(); await root.delete(recursive:true);});
    await db.execute('PRAGMA foreign_keys=ON');
    for (final sql in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s)=>s.trim()).where((s)=>s.isNotEmpty)) {await db.execute(sql);}
    for (final sql in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8,...retailSchemaV9,...retailSchemaV10]) {await db.execute(sql);}
    await db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager','m','test','Manager','manager')");
    await db.execute("INSERT INTO products(id,uuid,name,quantity,purchase_price,sale_price) VALUES(1,'p1','Product',10,6,10)");
    final repo = RetailBackupRepository(database:() async=>db, documents:() async=>root);
    const password = 'v11-receipt-backup-test';
    final oldBackup = await repo.export(password);
    for (final sql in receiptSchemaV11) {await db.execute(sql);}
    expect((await repo.inspect(oldBackup,password))['sales'],0);
    await db.execute("INSERT OR REPLACE INTO store_settings(key,value) VALUES('receipt_footer','First footer'),('receipt_terms','First terms'),('receipt_template','compact')");
    final sale=SaleModel(uuid:'sale-v11',invoiceNumber:'INV-V11',saleDate:DateTime.now(),subtotal:10,totalAmount:10,paymentMethod:'cash',paymentStatus:'paid',soldBy:1);
    final items=[SaleItemModel(uuid:'line-v11',saleId:0,productId:1,quantity:1,unitPrice:10,totalPrice:10)];
    Future<int> sell()=>db.transaction((tx)=>SaleRepository.postSale(tx,sale:sale,saleItems:items,sessionUuid:'manager'));
    final id=await sell();
    await db.execute("UPDATE store_settings SET value='Second footer' WHERE key='receipt_footer'");
    expect(await sell(),id);
    final row=(await db.query('sales',where:'id=?',whereArgs:[id])).single;
    expect(ReceiptPresentation.fromSale(row).footer,'First footer');
    expect(ReceiptPresentation.fromSale(row).terms,'First terms');
    expect(ReceiptPresentation.fromSale(row).template,'compact');
    expect(row['total_amount'],10);
    expect((await db.query('products')).single['quantity'],9);
    final saved=await repo.export(password);
    await repo.restore(saved,password);
    expect((await db.query('sales')).single['receipt_footer_snapshot'],'First footer');
    expect((await db.query('retail_money_sales')).single['total_minor'],1000);
    expect(await db.rawQuery('PRAGMA foreign_key_check'),isEmpty);
  },timeout:const Timeout(Duration(minutes:10)));
}
