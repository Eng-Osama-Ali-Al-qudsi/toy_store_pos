import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/store_provider.dart';
import 'package:toy_store_pos/modules/manager/presentation/screens/display_preferences_screen.dart';

class _DisplayProvider extends StoreProvider {
  int saveCalls = 0;

  @override
  Future<void> saveDisplayPreferences(StoreProfile profile) async {
    saveCalls++;
    throw StateError('Draft must not invoke persistence');
  }
}

void main() {
  testWidgets('display editor renders and changes preview without saving',
      (tester) async {
    final provider = _DisplayProvider();
    final original = provider.profile.toSettings();
    final previousCurrent = StoreProvider.current;
    StoreProvider.current = provider.profile;
    addTearDown(() => StoreProvider.current = previousCurrent);
    addTearDown(provider.dispose);
    const openKey = ValueKey('open_display');
    await tester.pumpWidget(ChangeNotifierProvider<StoreProvider>.value(
      value: provider,
      child: MaterialApp(
        locale: const Locale('ar', 'YE'),
        supportedLocales: const [Locale('ar', 'YE'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: openKey,
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const DisplayPreferencesScreen(),
                ),
              ),
              child: const Text('Open display'),
            ),
          ),
        ),
      ),
    ));
    final open = find.byKey(openKey);
    final section = find.byKey(DisplayPreferencesScreen.metricsSectionKey);
    final toggle = find.byKey(DisplayPreferencesScreen.metricToggleKey('profit'));
    final preview = find.byKey(DisplayPreferencesScreen.metricPreviewKey('profit'));
    final cancel = find.byKey(DisplayPreferencesScreen.cancelKey);
    final scrollable = find.descendant(
      of: find.byKey(DisplayPreferencesScreen.scrollKey),
      matching: find.byType(Scrollable),
    ).first;

    Future<void> reveal(Finder target, double delta) async {
      await tester.scrollUntilVisible(target, delta, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(target, findsOneWidget);
    }

    void expectUnchanged() {
      expect(provider.saveCalls, 0);
      expect(provider.profile.visibleMetrics, contains('profit'));
      expect(provider.profile.toSettings(), original);
      expect(StoreProvider.current.toSettings(), original);
    }

    await tester.tap(open);
    await tester.pumpAndSettle();
    await reveal(preview, 100);
    expect(find.descendant(of: preview, matching: find.text('الأرباح')),
        findsOneWidget);
    await reveal(section, 120);
    expect(find.descendant(of: section, matching: find.text('بطاقات لوحة التحكم')),
        findsOneWidget);
    await tester.tap(section);
    await tester.pumpAndSettle();
    await reveal(toggle, 120);
    expect(tester.widget<Checkbox>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await reveal(toggle, 120);
    expect(tester.widget<Checkbox>(toggle).value, isFalse);
    // Return to the preview region before checking that the draft removed profit.
    await reveal(find.byKey(DisplayPreferencesScreen.metricPreviewKey('sales')), -120);
    expect(preview, findsNothing);
    expectUnchanged();

    await reveal(cancel, 180);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(find.byType(DisplayPreferencesScreen), findsNothing);
    expect(open, findsOneWidget);
    expectUnchanged();

    await tester.tap(open);
    await tester.pumpAndSettle();
    await reveal(preview, 100);
    expect(find.descendant(of: preview, matching: find.text('الأرباح')),
        findsOneWidget);
    expectUnchanged();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
