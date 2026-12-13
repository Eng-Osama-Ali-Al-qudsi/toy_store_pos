import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'retail_design.dart';

/// Draft-only picker: the parent commits through its existing StoreProvider.
class AppearancePicker extends StatefulWidget {
  final Color initial;
  const AppearancePicker({super.key, required this.initial});

  static String hex(Color color) => (color.toARGB32() & 0xFFFFFF)
      .toRadixString(16)
      .padLeft(6, '0')
      .toUpperCase();

  static const swatches = [
    'FFFFFF',
    '111827',
    '16A34A',
    '0F766E',
    '243B55',
    '1565C0',
    '5B347D',
    'C78D42',
    'F57C00',
    'E0F2F1',
    'FFF4D9',
    '475569',
  ];
  static const hexFieldKey = ValueKey('appearance_picker.hex');
  static const resetKey = ValueKey('appearance_picker.reset');
  static const cancelKey = ValueKey('appearance_picker.cancel');
  static const selectKey = ValueKey('appearance_picker.select');

  @override
  State<AppearancePicker> createState() => _AppearancePickerState();
}

class _AppearancePickerState extends State<AppearancePicker> {
  late HSVColor hsv = HSVColor.fromColor(widget.initial);
  late final TextEditingController hex =
      TextEditingController(text: AppearancePicker.hex(widget.initial));
  String? error;

  void update(HSVColor value) => setState(() {
        hsv = value;
        hex.text = AppearancePicker.hex(value.toColor());
        error = null;
      });

  void fromHex(String value) {
    final normalized = value.trim().replaceFirst('#', '');
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(normalized)) {
      setState(() => error =
          RetailDesign.tr(context, 'أدخل ست خانات', 'Enter six hex digits'));
      return;
    }
    setState(() {
      hsv = HSVColor.fromColor(
          Color(0xFF000000 | int.parse(normalized, radix: 16)));
      error = null;
    });
  }

  @override
  void dispose() {
    hex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = hsv.toColor();
    final ink = RetailDesign.inkOn(color);
    final scheme = Theme.of(context).colorScheme;
    String tr(String ar, String en) => RetailDesign.tr(context, ar, en);
    return AlertDialog(
      scrollable: true,
      title: Text(tr('اختيار اللون', 'Choose color')),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outline),
              ),
              child: Text(
                '#${AppearancePicker.hex(color)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: ink, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 340,
              height: 132,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  void position(Offset offset) {
                    if (width <= 0 || !width.isFinite) return;
                    update(hsv
                        .withSaturation(
                            (offset.dx / width).clamp(0.0, 1.0).toDouble())
                        .withValue(
                            (1 - offset.dy / 132).clamp(0.0, 1.0).toDouble()));
                  }

                  return Semantics(
                    label: tr(
                      'لوحة التشبع والإضاءة؛ يمكن استخدام أشرطة التحكم أسفلها',
                      'Saturation and brightness; sliders also available below',
                    ),
                    child: GestureDetector(
                      onTapDown: (event) => position(event.localPosition),
                      onPanUpdate: (event) => position(event.localPosition),
                      child: SizedBox(
                        height: 132,
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                                    Colors.white,
                                    HSVColor.fromAHSV(1, hsv.hue, 1, 1)
                                        .toColor(),
                                  ]),
                                ),
                              ),
                            ),
                            const Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.transparent, Colors.black],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: (width - 18) * hsv.saturation,
                              top: 114 * (1 - hsv.value),
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: ink, width: 3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 8,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.red,
                  Colors.yellow,
                  Colors.green,
                  Colors.cyan,
                  Colors.blue,
                  Colors.purple,
                  Colors.red,
                ]),
              ),
            ),
            Text(tr('درجة اللون', 'Hue')),
            Slider(
                value: hsv.hue,
                max: 360,
                onChanged: (v) => update(hsv.withHue(v))),
            Text(tr('التشبع', 'Saturation')),
            Slider(
                value: hsv.saturation,
                onChanged: (v) => update(hsv.withSaturation(v))),
            Text(tr('الإضاءة', 'Brightness')),
            Slider(
                value: hsv.value, onChanged: (v) => update(hsv.withValue(v))),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final code in AppearancePicker.swatches)
                  Semantics(
                    label: '#$code',
                    button: true,
                    child: InkWell(
                      onTap: () => update(HSVColor.fromColor(
                          Color(0xFF000000 | int.parse(code, radix: 16)))),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(0xFF000000 | int.parse(code, radix: 16)),
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.outline),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: AppearancePicker.hexFieldKey,
              controller: hex,
              decoration: InputDecoration(
                labelText: tr('HEX (اختياري)', 'HEX (optional)'),
                errorText: error,
                suffixIcon: IconButton(
                  tooltip: tr('نسخ اللون', 'Copy color'),
                  icon: const Icon(Icons.copy),
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: '#${AppearancePicker.hex(color)}'),
                  ),
                ),
              ),
              onChanged: fromHex,
            ),
            Text('${tr('تباين النص التلقائي', 'Automatic text contrast')}: '
                '${RetailDesign.contrast(color, ink).toStringAsFixed(2)}'),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: AppearancePicker.resetKey,
          onPressed: () => update(HSVColor.fromColor(widget.initial)),
          child: Text(tr('استعادة', 'Reset')),
        ),
        TextButton(
          key: AppearancePicker.cancelKey,
          onPressed: () => Navigator.pop(context),
          child: Text(tr('إلغاء', 'Cancel')),
        ),
        FilledButton(
          key: AppearancePicker.selectKey,
          onPressed: error == null
              ? () => Navigator.pop(context, AppearancePicker.hex(color))
              : null,
          child: Text(tr('اختيار', 'Select')),
        ),
      ],
    );
  }
}
