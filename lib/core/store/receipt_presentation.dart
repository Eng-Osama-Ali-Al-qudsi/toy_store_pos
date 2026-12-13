import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'store_profile.dart';

/// Presentation metadata only. Never modifies totals, tax or payment values.
class ReceiptPresentation {
  static const columns = ['receipt_footer_snapshot', 'receipt_terms_snapshot', 'receipt_template_snapshot', 'receipt_logo_snapshot'];
  final String footer, terms, template, logoPath;
  final bool historicalUnknown;
  const ReceiptPresentation({required this.footer, required this.terms, required this.template, required this.logoPath, this.historicalUnknown = false});
  factory ReceiptPresentation.fromSale(Map<String, Object?> sale) => ReceiptPresentation(
    footer: sale['receipt_footer_snapshot'] as String? ?? '',
    terms: sale['receipt_terms_snapshot'] as String? ?? '',
    template: sale['receipt_template_snapshot'] == 'compact' ? 'compact' : 'classic',
    logoPath: sale['receipt_logo_snapshot'] as String? ?? '',
    historicalUnknown: sale['receipt_footer_snapshot'] == null,
  );
  bool get compact => template == 'compact';
  double get headingSize => compact ? 12 : 16;
  static Map<String, Object?> values(Map<String, String> settings) {
    final profile = StoreProfile.fromSettings(settings);
    return {columns[0]: profile.receiptFooter, columns[1]: profile.receiptTerms, columns[2]: profile.receiptTemplate, columns[3]: profile.logoPath};
  }
  /// Production V11 always has these columns. Earlier schema fixtures deliberately
  /// remain supported by the transaction API; they cannot capture a V11 snapshot.
  static Future<Map<String, Object?>> capture(DatabaseExecutor tx, Map<String, String> settings) async {
    final schema = await tx.rawQuery('PRAGMA table_info(sales)');
    final names = schema.map((row) => row['name']).toSet();
    if (!names.contains(columns.first)) return {};
    if (!columns.every(names.contains)) throw StateError('Incomplete receipt schema');
    return values(settings);
  }
  Future<Uint8List?> logoBytes() async {
    if (logoPath.isEmpty) return null;
    try {
      final root = await getApplicationDocumentsDirectory();
      final directory = p.normalize(p.join(root.path, 'store_brand'));
      final path = p.normalize(logoPath);
      if (p.dirname(path) != directory || !RegExp(r'^[A-Za-z0-9_-]+\.png$').hasMatch(p.basename(path))) return null;
      final file = File(path);
      if (await FileSystemEntity.type(path, followLinks: false) != FileSystemEntityType.file) return null;
      final length = await file.length();
      if (length < 8 || length > 5 * 1024 * 1024) return null;
      final bytes = await file.readAsBytes();
      if (bytes[0] != 137 || bytes[1] != 80 || bytes[2] != 78 || bytes[3] != 71) return null;
      return bytes;
    } catch (_) { return null; }
  }
}
