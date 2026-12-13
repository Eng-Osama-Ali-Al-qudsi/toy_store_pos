import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'store_provider.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  final Color? color;
  const BrandLogo({super.key, this.size = 48, this.color});
  @override
  Widget build(BuildContext context) {
    final path = StoreProvider.current.logoPath;
    Widget fallback() => Icon(Icons.storefront_rounded, size: size, color: color);
    if (path.isEmpty) return fallback();
    return Image.file(File(path), width: size, height: size, fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => fallback());
  }
}

class LogoFiles {
  static Future<String?> pick() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['png', 'jpg', 'jpeg'], withData: false);
    if (result == null) return null;
    final source = result.files.single;
    if (source.path == null || source.size > 5 * 1024 * 1024 || source.size == 0) throw ArgumentError('اختر صورة PNG أو JPEG لا تتجاوز 5 MB');
    final Uint8List bytes = await File(source.path!).readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) throw ArgumentError('الصورة كبيرة جدًا');
    final png = bytes.length >= 8 && bytes[0] == 137 && bytes[1] == 80 && bytes[2] == 78 && bytes[3] == 71;
    final jpg = bytes.length >= 3 && bytes[0] == 255 && bytes[1] == 216 && bytes[2] == 255;
    if (!png && !jpg) throw ArgumentError('صيغة الصورة غير مدعومة');
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    if (descriptor.width > 10000 || descriptor.height > 10000) {descriptor.dispose(); buffer.dispose(); throw ArgumentError('أبعاد الصورة كبيرة جدًا');}
    final scale = 512 / (descriptor.width > descriptor.height ? descriptor.width : descriptor.height);
    final factor = scale < 1 ? scale : 1.0;
    final codec = await descriptor.instantiateCodec(targetWidth: (descriptor.width * factor).round().clamp(1, 512).toInt(), targetHeight: (descriptor.height * factor).round().clamp(1, 512).toInt());
    try {
      final frame = await codec.getNextFrame();
      try {
        final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('تعذر معالجة الصورة');
        final dir = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'store_brand'));
        await dir.create(recursive: true);
        final file = File(p.join(dir.path, '${const Uuid().v4()}.png'));
        await file.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
        return file.path;
      } finally { frame.image.dispose(); }
    } finally { codec.dispose(); descriptor.dispose(); buffer.dispose(); }
  }
}
