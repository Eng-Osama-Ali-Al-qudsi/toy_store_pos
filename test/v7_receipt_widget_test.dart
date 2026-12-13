import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/store_provider.dart';
import 'package:toy_store_pos/modules/manager/presentation/screens/store_identity_screen.dart';

// An existing, non-default identity. Spy on the real provider's persistence
// boundary so even an accidental save attempt fails the test without touching DB.
class _IdentityProvider extends StoreProvider {
  @override
  final StoreProfile profile = const StoreProfile(
    name: 'متجر الاختبار',
    receiptFooter: 'رسالة المتجر المحفوظة',
    phone: '123456789',
    fontChoice: 'system',
  );
  int saveCalls = 0;

  @override
  Future<void> save(StoreProfile profile, {bool suggestCategories = false}) async {
    saveCalls++;
    throw StateError('Draft must not invoke persistence');
  }
}

void main() {
  testWidgets(
    'identity editor previews and resets receipt footer without persisting draft',
    (tester) async {
      final provider = _IdentityProvider();
      final original = provider.profile.toSettings();
      final previousCurrent = StoreProvider.current;
      StoreProvider.current = provider.profile;
      addTearDown(() => StoreProvider.current = previousCurrent);
      addTearDown(provider.dispose);
      const openKey = ValueKey('open_identity');
      await tester.pumpWidget(ChangeNotifierProvider<StoreProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                key: openKey,
                onPressed: () {
                  Navigator.of(context).push<void>(MaterialPageRoute<void>(
                    builder: (_) => const StoreIdentityScreen(),
                  ));
                },
                child: const Text('Open identity'),
              ),
            ),
          ),
        ),
      ));
      final open = find.byKey(openKey);
      final field = find.byKey(StoreIdentityScreen.receiptFooterFieldKey);
      final preview = find.byKey(StoreIdentityScreen.receiptFooterPreviewKey);
      final reset = find.byKey(StoreIdentityScreen.receiptFooterResetKey);
      final cancel = find.byKey(StoreIdentityScreen.cancelKey);
      final scrollable = find.descendant(
        of: find.byKey(StoreIdentityScreen.scrollKey),
        matching: find.byType(Scrollable),
      ).first;

      Future<void> reveal(Finder target, double delta) async {
        await tester.scrollUntilVisible(target, delta, scrollable: scrollable);
        await tester.pumpAndSettle();
        expect(target, findsOneWidget);
      }

      void expectUnchanged() {
        expect(provider.saveCalls, 0);
        expect(provider.profile.toSettings(), original);
        expect(StoreProvider.current.toSettings(), original);
      }

      await tester.tap(open);
      await tester.pumpAndSettle();
      await reveal(field, 180);
      expect(tester.widget<TextField>(field).controller!.text,
          original['receipt_footer']);
      await tester.enterText(field, 'شكراً لثقتكم');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await reveal(preview, 120);
      expect(tester.widget<Text>(preview).data, 'شكراً لثقتكم');
      expectUnchanged();

      await reveal(reset, 120);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      // A ListView may dispose a child that is no longer in the viewport.
      // Scroll upward and resolve the finder again before reading its widget.
      await reveal(field, -120);
      expect(tester.widget<TextField>(field).controller!.text,
          StoreProfile.defaultReceiptFooter);
      await reveal(preview, 120);
      expect(tester.widget<Text>(preview).data, StoreProfile.defaultReceiptFooter);
      expectUnchanged();

      await reveal(cancel, 180);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byType(StoreIdentityScreen), findsNothing);
      expect(open, findsOneWidget);
      expectUnchanged();

      // Reopening after cancellation must load the saved custom identity,
      // not the edited or reset draft from the preceding route.
      await tester.tap(open);
      await tester.pumpAndSettle();
      await reveal(field, 180);
      expect(tester.widget<TextField>(field).controller!.text,
          original['receipt_footer']);
      await reveal(preview, 120);
      expect(tester.widget<Text>(preview).data, original['receipt_footer']);
      expectUnchanged();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
