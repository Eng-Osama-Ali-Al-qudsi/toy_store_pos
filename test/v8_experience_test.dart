import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:toy_store_pos/core/localization/locale_provider.dart';
import 'package:toy_store_pos/core/rbac/auth/auth_service.dart';
import 'package:toy_store_pos/core/store/initial_store_options.dart';
import 'package:toy_store_pos/core/store/setup_draft.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/store_schema.dart';
import 'package:toy_store_pos/core/theme/retail_design.dart';
import 'package:toy_store_pos/core/theme/theme_provider.dart';
import 'package:toy_store_pos/features/retail/data/accounting_schema.dart';
import 'package:toy_store_pos/features/retail/data/closure_schema.dart';
import 'package:toy_store_pos/features/retail/data/credit_schema.dart';
import 'package:toy_store_pos/features/retail/data/purchase_return_schema.dart';
import 'package:toy_store_pos/features/retail/data/retail_schema.dart';
import 'package:toy_store_pos/modules/manager/data/models/user_model.dart';
import 'package:toy_store_pos/shared/screens/first_run_wizard_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('secure setup checkpoint roundtrip excludes all credentials', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const draft = SetupDraft();
    await draft.save({'page':'5','name':'متجر','username':'manager','password':'never-save','confirmPassword':'never-save','password_hash':'never-save'});
    final saved = await draft.load();
    expect(saved, {'page':'5','name':'متجر','username':'manager'});
    final raw = await draft.storage.read(key: SetupDraft.storageKey);
    expect(raw, isNot(contains('never-save')));
    await draft.clear();
    expect(await draft.load(), isEmpty);
  });
  test('font size setting persists and legacy or invalid values default safely', () {
    const profile = StoreProfile(fontPercent: 115);
    expect(StoreProfile.fromSettings(profile.toSettings()).fontScale, 1.15);
    expect(StoreProfile.fromSettings({}).fontPercent, 100);
    expect(StoreProfile.fromSettings({'brand_font_percent':'999'}).fontPercent, 100);
    expect(const StoreProfile(fontPercent: 121).validate(), isNotNull);
  });
  test('actual first manager transaction creates unit and zero wallet, rejects existing manager', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await db.execute('PRAGMA foreign_keys=ON');
    for(final sql in File('docs/schema_v4.sql').readAsStringSync().split(';').map((s)=>s.trim()).where((s)=>s.isNotEmpty)) {
      await db.execute(sql);
    }
    for(final sql in [...storeSchemaV5,...retailSchemaV6,...retailSchemaV7,...retailSchemaV8,...retailSchemaV9,...retailSchemaV10]) {
      await db.execute(sql);
    }
    final user = UserModel(uuid:'first',username:'first',passwordHash:'fixture',fullName:'First',role:'manager');
    const profile = StoreProfile(name:'New store',hiddenMenu:'attendance',fontPercent:110);
    await expectLater(db.transaction((tx)=>AuthService.postFirstManager(tx,user,profile,const InitialStoreOptions(unitName:'قطعة',dimension:'mass',walletName:'Wallet'))),throwsStateError);
    expect(await db.query('users'),isEmpty);
    expect(await db.query('wallets'),isEmpty);
    expect(await db.query('store_settings',where:"key='store_name'"),isEmpty);
    final id = await db.transaction((tx)=>AuthService.postFirstManager(tx,user,profile,const InitialStoreOptions(unitName:'Bundle',walletName:'Wallet')));
    final wallet=(await db.query('wallets')).single;
    expect(wallet['created_by'],id);
    expect(wallet['current_balance'],0);
    expect((await db.query('retail_units',where:'name=?',whereArgs:['Bundle'])).single['dimension'],'count');
    expect(await db.query('cashbox_transactions'),isEmpty);
    expect(await db.query('retail_journals'),isEmpty);
    final saved=StoreProfile.fromSettings({for(final row in await db.query('store_settings')) row['key'] as String:row['value'] as String});
    expect(saved.name,'New store');
    expect(saved.visibleMenu,isNot(contains('attendance')));
    expect(saved.fontPercent,110);
    await expectLater(db.transaction((tx)=>AuthService.postFirstManager(tx,user,const StoreProfile(name:'Overwrite'),const InitialStoreOptions())),throwsStateError);
    expect((await db.query('users')).length,1);
    expect((await db.query('store_settings',where:"key='store_name'")).single['value'],'New store');
    expect(await db.rawQuery('PRAGMA foreign_key_check'),isEmpty);
  });
  testWidgets('responsive shell preserves tab and supports dark RTL and light LTR', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 640);
    var index = 0;
    await tester.pumpWidget(MaterialApp(theme:ThemeData.light(),home:StatefulBuilder(builder:(context,change)=>RetailShell(index:index,onSelected:(value)=>change(()=>index=value),destinations:const [NavigationDestination(icon:Icon(Icons.home),label:'Home'),NavigationDestination(icon:Icon(Icons.receipt),label:'Sales')],body:Text('Selected $index')))));
    expect(find.byType(NavigationBar),findsOneWidget);
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    expect(find.text('Selected 1'),findsOneWidget);
    tester.view.physicalSize=const Size(1000,700);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail),findsOneWidget);
    expect(find.byType(NavigationBar),findsNothing);
    expect(find.text('Selected 1'),findsOneWidget);
    await tester.pumpWidget(MaterialApp(theme:ThemeData.dark(),home:Directionality(textDirection:TextDirection.rtl,child:RetailShell(index:1,onSelected:(_){},destinations:const [NavigationDestination(icon:Icon(Icons.home),label:'الرئيسية'),NavigationDestination(icon:Icon(Icons.receipt),label:'المبيعات')],body:const Text('مبيعات')))));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('resuming a saved review forces password reentry before final setup', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await const SetupDraft().save({'page':'5','name':'Store','fullName':'Manager','username':'manager'});
    await tester.pumpWidget(MultiProvider(providers:[ChangeNotifierProvider(create:(_)=>LocaleProvider()),ChangeNotifierProvider(create:(_)=>ThemeProvider())],child:const MaterialApp(home:FirstRunWizardScreen())));
    await tester.pumpAndSettle();
    expect(find.text(' 5/6'),findsOneWidget);
    final passwordFields=find.byWidgetPredicate((widget)=>widget is TextField&&widget.obscureText);
    expect(passwordFields,findsNWidgets(2));
    for(final field in tester.widgetList<TextField>(passwordFields)) {expect(field.controller!.text,isEmpty);}
    expect(tester.takeException(),isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
