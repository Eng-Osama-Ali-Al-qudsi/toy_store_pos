import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../core/theme/retail_design.dart';

class ReceiptPreviewScreen extends StatelessWidget {
  final Uint8List bytes;
  final String invoice;
  const ReceiptPreviewScreen({super.key, required this.bytes, required this.invoice});
  String get fileName => 'invoice_${invoice.replaceAll(RegExp(r"[^A-Za-z0-9_-]"), "_")}.pdf';
  Future<void> save(BuildContext context) async {
    try {
      final path = await FilePicker.platform.saveFile(dialogTitle: 'Save PDF', fileName: fileName, bytes: bytes);
      if (!context.mounted || path == null) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(RetailDesign.tr(context, 'تم حفظ الفاتورة', 'Invoice saved'))));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(RetailDesign.tr(context, 'تعذر حفظ الفاتورة', 'Could not save invoice'))));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(RetailDesign.tr(context, 'معاينة الفاتورة', 'Invoice preview')), actions: [IconButton(tooltip: RetailDesign.tr(context, 'حفظ PDF', 'Save PDF'), onPressed: () => save(context), icon: const Icon(Icons.save_alt))]),
    body: PdfPreview(build: (_) async => bytes, initialPageFormat: PdfPageFormat.roll80,
      canChangePageFormat: false, canChangeOrientation: false, canDebug: false,
      pdfFileName: fileName),
  );
}
