import 'dart:convert';

/// Decimal input is parsed before arithmetic. Legacy prices are adapted at 2 decimals.
class RetailRules {
  static int scaled(String input, int scale) {
    final s = input.trim();
    final m = RegExp(r'^([0-9]+)(?:\.([0-9]+))?$').firstMatch(s);
    if (m == null) throw const FormatException('أدخل رقمًا موجبًا صالحًا');
    final fraction = m.group(2) ?? '';
    if (fraction.length > scale && fraction.substring(scale).contains(RegExp('[1-9]'))) {
      throw const FormatException('دقة الكسور أكبر من المسموح');
    }
    final digits = '${fraction}000000000'.substring(0, scale);
    final n = BigInt.parse(m.group(1)! + digits);
    if (n > BigInt.from(9000000000000)) throw const FormatException('القيمة كبيرة جدًا');
    return n.toInt();
  }
  static int minor(num value) {
    if (!value.isFinite || value < 0) throw const FormatException('قيمة مالية غير صالحة');
    final rounded = value.toStringAsFixed(2);
    if ((double.parse(rounded) - value).abs() > 0.0000001) throw const FormatException('السعر يدعم منزلتين عشريتين فقط');
    return scaled(rounded, 2);
  }
  static int lineMinor(int price,int quantity) {
    if(price<0||quantity<=0)throw const FormatException('قيمة أو كمية غير صالحة');
    final value=BigInt.from(price)*BigInt.from(quantity);
    if(value>BigInt.from(9000000000000))throw const FormatException('إجمالي السطر كبير جدًا');
    return value.toInt();
  }
  static int baseQuantity(String quantity, int numerator, int denominator) {
    if (numerator <= 0 || denominator <= 0) throw const FormatException('تحويل غير صالح');
    final n = BigInt.from(scaled(quantity, 6)) * BigInt.from(numerator);
    final d = BigInt.from(denominator) * BigInt.from(1000000);
    if (n <= BigInt.zero || n % d != BigInt.zero || n ~/ d > BigInt.from(2147483647)) {
      throw const FormatException('الكمية لا تمثل عددًا صحيحًا من أصغر وحدة مخزون');
    }
    return (n ~/ d).toInt();
  }
  static const kinds = ['text','integer','decimal','date','time','choice','multi','boolean','color','size','image','barcode','unit'];
  static String validateField(Map<String, Object?> field, String input) {
    final s = input.trim();
    if (s.isEmpty) {
      if (field['required'] == 1) throw FormatException('${field['name']}: حقل مطلوب');
      return '';
    }
    if (s.length > 2000) throw const FormatException('القيمة طويلة جدًا');
    final kind = field['kind'];
    final options = (jsonDecode(field['options'] as String) as List).cast<String>();
    switch (kind) {
      case 'integer': if (int.tryParse(s) == null) throw const FormatException('عدد صحيح مطلوب'); break;
      case 'decimal': if (!RegExp(r'^-?[0-9]+(?:\.[0-9]+)?$').hasMatch(s) || !(double.tryParse(s)?.isFinite ?? false)) throw const FormatException('عدد عشري مطلوب'); break;
      case 'date': final d = DateTime.tryParse(s); if (d == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s) || d.toIso8601String().substring(0,10) != s) throw const FormatException('تاريخ YYYY-MM-DD مطلوب'); break;
      case 'time': if (!RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(s)) throw const FormatException('وقت HH:mm مطلوب'); break;
      case 'choice': if (!options.contains(s)) throw const FormatException('اختر قيمة من القائمة'); break;
      case 'multi': final values = s.split(',').map((v)=>v.trim()).toSet(); if (!values.every(options.contains)) throw const FormatException('خيارات غير صالحة'); break;
      case 'boolean': if (!['true','false'].contains(s)) throw const FormatException('true أو false'); break;
      case 'color': if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(s)) throw const FormatException('لون HEX مطلوب'); break;
    }
    final pattern = field['pattern'] as String? ?? '';
    if (pattern.isNotEmpty && !RegExp(pattern).hasMatch(s)) throw FormatException('${field['name']}: القيمة لا تطابق قاعدة التحقق');
    return s;
  }
}
