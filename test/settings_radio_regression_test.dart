import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toy_store_pos/core/localization/app_localizations.dart';
import 'package:toy_store_pos/core/localization/locale_provider.dart';
import 'package:toy_store_pos/core/theme/theme_provider.dart';
import 'package:toy_store_pos/modules/manager/data/models/user_model.dart';
import 'package:toy_store_pos/modules/worker/presentation/screens/worker_settings_screen.dart';

void main() {
  testWidgets('worker RadioGroup persists theme and language independently',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_theme_mode': 'light',
      'app_locale': 'en',
    });
    final theme = ThemeProvider();
    final locale = LocaleProvider();
    final user = UserModel(
      uuid: 'fixture-worker',
      username: 'fixture',
      passwordHash: 'synthetic',
      fullName: 'Test Worker',
      role: 'worker',
    );
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: locale),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (_, theme, locale, __) => MaterialApp(
          locale: locale.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: theme.themeMode,
          home: WorkerSettingsScreen(user: user),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final dark = find.byWidgetPredicate((widget) =>
        widget is RadioListTile<ThemeMode> && widget.value == ThemeMode.dark);
    await tester.ensureVisible(dark);
    await tester.tap(dark);
    await tester.pumpAndSettle();
    expect(theme.themeMode, ThemeMode.dark);
    expect(locale.currentLanguage, 'en');
    final arabic = find.byWidgetPredicate(
        (widget) => widget is RadioListTile<String> && widget.value == 'ar');
    await tester.ensureVisible(arabic);
    await tester.tap(arabic);
    await tester.pumpAndSettle();
    expect(locale.currentLanguage, 'ar');
    expect(theme.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_theme_mode'), 'dark');
    expect(prefs.getString('app_locale'), 'ar');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    theme.dispose();
    locale.dispose();
  });
}
