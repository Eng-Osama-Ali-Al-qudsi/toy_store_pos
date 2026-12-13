import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toy_store_pos/app.dart';
import 'package:toy_store_pos/core/theme/theme_provider.dart';
import 'package:toy_store_pos/core/localization/locale_provider.dart';
import 'package:toy_store_pos/core/store/brand_logo.dart';
import 'package:toy_store_pos/core/store/store_provider.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';

void main() {
  testWidgets('ToyStoreApp starts with its required providers', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => StoreProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
    ], child: const ToyStoreApp()));
    expect(find.byType(ToyStoreApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('brand logo falls back to store icon without a file', (tester) async {
    StoreProvider.current = const StoreProfile();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BrandLogo())));
    expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);
  });
}
