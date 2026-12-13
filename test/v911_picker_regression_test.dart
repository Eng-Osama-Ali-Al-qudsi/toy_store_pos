import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_store_pos/core/theme/appearance_picker.dart';

void main() {
  testWidgets('appearance picker validates, previews, copies, resets and cancels',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1100);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    String? result;
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(builder: (context) => TextButton(
          onPressed: () async {
            result = await showDialog<String>(
              context: context,
              builder: (_) => const AppearancePicker(initial: Color(0xFF243B55)),
            );
          },
          child: const Text('Open picker'),
        )),
      ),
    ));
    final field = find.byKey(AppearancePicker.hexFieldKey);
    final select = find.byKey(AppearancePicker.selectKey);
    final reset = find.byKey(AppearancePicker.resetKey);
    final cancel = find.byKey(AppearancePicker.cancelKey);
    String hexValue() => tester.widget<TextField>(field).controller!.text;

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(3));
    await tester.ensureVisible(field);
    expect(hexValue(), '243B55');
    await tester.enterText(field, 'invalid');
    await tester.pumpAndSettle();
    expect(find.text('Enter six hex digits'), findsOneWidget);
    expect(tester.widget<FilledButton>(select).onPressed, isNull);
    await tester.enterText(field, 'FFFFFF');
    await tester.pumpAndSettle();
    expect(find.text('#FFFFFF'), findsOneWidget);
    expect(find.text('Automatic text contrast: 21.00'), findsOneWidget);
    final copy = find.byTooltip('Copy color');
    await tester.ensureVisible(copy);
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(copied, '#FFFFFF');
    await tester.tap(reset);
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    expect(hexValue(), '243B55');
    expect(tester.widget<FilledButton>(select).onPressed, isNotNull);
    await tester.enterText(field, '000000');
    await tester.pumpAndSettle();
    await tester.tap(select);
    await tester.pumpAndSettle();
    expect(result, '000000');

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    expect(hexValue(), '243B55');
    await tester.enterText(field, 'FFFFFF');
    await tester.pumpAndSettle();
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.byType(AppearancePicker), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
