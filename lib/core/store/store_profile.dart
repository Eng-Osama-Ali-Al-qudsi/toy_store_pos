import 'package:flutter/material.dart';
import 'business_preset.dart';

class StoreProfile {
  static const productName = 'نظام إدارة المتاجر';
  static const legacyName = 'محل بيت الطفل للألعاب';
  static const defaultPrimary = '2E7D32';
  static const defaultSecondary = 'F57C00';
  static const defaultAccent = '1565C0';
  static const defaultReceiptFooter = 'شكراً لزيارتكم! نتمنى لكم يوماً سعيداً';
  final String receiptFooter, receiptTerms, receiptTemplate;
  static const defaultReceiptTerms = 'البضاعة المباعة تُرجع وتُستبدل خلال 3 أيام مع إحضار الفاتورة';
  static const receiptTemplates = ['classic', 'compact'];
  final String name, businessType, customType, phone, address, taxNumber, logoPath, description;
  final int cardRadius, buttonRadius, fontPercent;
  double get fontScale => fontPercent / 100;
  final String primaryHex, secondaryHex, accentHex;
  final String fontChoice, surfaceChoice, menuOrder;
  final String hiddenMenu, dashboardOrder, hiddenMetrics, shortcutOrder, hiddenShortcuts;
  final bool showTrend, adaptiveContrast;
  final int defaultPeriod;
  static const metricKeys = ['sales','invoices','profit','expenses','cashbox','wallets','inventory','receivables'];
  static const optionalMenuKeys = ['customers','attendance'];
  static const periodDays = [1,7,30,365];
  static List<String> orderedKeys(String raw, List<String> allowed) {
    final result = raw.split(',').where(allowed.contains).toSet().toList();
    return [...result, ...allowed.where((key) => !result.contains(key))];
  }
  List<String> get visibleMenu => orderedMenu.where((key) => !optionalMenuKeys.contains(key) || !hiddenMenu.split(',').contains(key)).toList();
  List<String> get visibleMetrics => orderedKeys(dashboardOrder, metricKeys).where((key) => !hiddenMetrics.split(',').contains(key)).toList();
  List<String> get visibleShortcuts => orderedKeys(shortcutOrder, menuKeys).where((key)=>visibleMenu.contains(key)&&!hiddenShortcuts.split(',').contains(key)).toList();
  static const menuKeys=['purchases','suppliers','customers','expenses','cashbox','wallets','employees','reports','attendance','settings'];
  List<String> get orderedMenu {
    final result=menuOrder.split(',').where(menuKeys.contains).toSet().toList();
    return [...result,...menuKeys.where((key)=>!result.contains(key))];
  }
  String? get fontFamily => fontChoice == 'system' ? null : 'Cairo';
  Color background(bool dark) {
    if (surfaceChoice == 'plain') return dark ? const Color(0xFF121212) : Colors.white;
    if (surfaceChoice == 'soft') return dark ? const Color(0xFF17212B) : const Color(0xFFF0F4F7);
    return dark ? const Color(0xFF121212) : const Color(0xFFF5F5F5);
  }
  const StoreProfile({this.name = productName, this.businessType = 'general',
    this.customType = '', this.phone = '', this.address = '', this.taxNumber = '',
    this.logoPath = '', this.description = '', this.receiptFooter = defaultReceiptFooter, this.receiptTerms = defaultReceiptTerms, this.receiptTemplate = 'classic', this.cardRadius = 16, this.buttonRadius = 12, this.fontPercent = 100, this.primaryHex = defaultPrimary,
    this.secondaryHex = 'F57C00', this.accentHex = defaultAccent,
    this.fontChoice = 'cairo', this.surfaceChoice = 'default', this.menuOrder = '', this.hiddenMenu = '', this.dashboardOrder = '', this.hiddenMetrics = '', this.shortcutOrder = '', this.hiddenShortcuts = '', this.showTrend = true, this.adaptiveContrast = false, this.defaultPeriod = 1});

  factory StoreProfile.fromSettings(Map<String, String> s) => StoreProfile(
    description: s['store_description'] ?? '',
    receiptFooter: s['receipt_footer'] ?? defaultReceiptFooter,
    receiptTerms: s['receipt_terms'] ?? defaultReceiptTerms,
    receiptTemplate: receiptTemplates.contains(s['receipt_template']) ? s['receipt_template']! : 'classic',
    menuOrder: s['manager_menu_order'] ?? '',
    hiddenMenu: s['manager_hidden_menu'] ?? '', dashboardOrder: s['dashboard_order'] ?? '',
    hiddenMetrics: s['dashboard_hidden'] ?? '', shortcutOrder: s['dashboard_shortcuts'] ?? '', hiddenShortcuts: s['dashboard_shortcuts_hidden'] ?? '',
    showTrend: s['dashboard_trend'] != '0',
    adaptiveContrast: s['brand_adaptive_contrast'] == '1',
    defaultPeriod: periodDays.contains(int.tryParse(s['dashboard_period'] ?? '')) ? int.parse(s['dashboard_period']!) : 1,
    fontChoice: s['brand_font'] == 'system' ? 'system' : 'cairo',
    surfaceChoice: ['soft','plain'].contains(s['brand_surface']) ? s['brand_surface']! : 'default',
    fontPercent: _fontPercent(s['brand_font_percent']),
    cardRadius: _radius(s['brand_card_radius'],16), buttonRadius: _radius(s['brand_button_radius'],12),
    name: (s['store_name'] ?? '').trim().isEmpty ? productName : s['store_name']!.trim(),
    businessType: BusinessPreset.byId(s['business_type'] ?? 'general').id,
    customType: s['business_custom'] ?? '', phone: s['store_phone'] ?? '',
    address: s['store_address'] ?? '', taxNumber: s['store_tax_number'] ?? '',
    logoPath: s['brand_logo'] ?? '', primaryHex: s['brand_primary'] ?? defaultPrimary,
    secondaryHex: s['brand_secondary'] ?? 'F57C00', accentHex: s['brand_accent'] ?? defaultAccent);
  static int _fontPercent(String? raw) {
    final value = int.tryParse(raw ?? '');
    return value != null && value >= 85 && value <= 120 ? value : 100;
  }
  static int _radius(String? raw,int fallback) {final n=int.tryParse(raw??'');return n!=null&&n>=0&&n<=32?n:fallback;}
  Map<String, String> toSettings() => {
    'manager_menu_order':orderedMenu.join(','),
    'manager_hidden_menu':optionalMenuKeys.where(hiddenMenu.split(',').contains).join(','),
    'dashboard_order':orderedKeys(dashboardOrder,metricKeys).join(','),
    'dashboard_hidden':metricKeys.where(hiddenMetrics.split(',').contains).join(','),
    'dashboard_shortcuts':orderedKeys(shortcutOrder,menuKeys).join(','),
    'dashboard_shortcuts_hidden':menuKeys.where(hiddenShortcuts.split(',').contains).join(','),
    'dashboard_trend':showTrend?'1':'0', 'dashboard_period':'$defaultPeriod',
    'brand_adaptive_contrast':adaptiveContrast?'1':'0',
    'brand_font':fontChoice,'brand_surface':surfaceChoice, 'brand_font_percent':'$fontPercent',
    'receipt_footer':receiptFooter.trim(),
    'receipt_terms':receiptTerms.trim(), 'receipt_template':receiptTemplate,
    'store_description':description.trim(),'brand_card_radius':'$cardRadius','brand_button_radius':'$buttonRadius',
    'store_name': name.trim(), 'business_type': businessType, 'business_custom': customType.trim(),
    'store_phone': phone.trim(), 'store_address': address.trim(), 'store_tax_number': taxNumber.trim(),
    'brand_logo': logoPath, 'brand_primary': normalizeHex(primaryHex),
    'brand_secondary': normalizeHex(secondaryHex), 'brand_accent': normalizeHex(accentHex),
  };
  static String normalizeHex(String s) => s.trim().replaceFirst(RegExp(r'^#'), '').toUpperCase();
  static bool validHex(String s) => RegExp(r'^[0-9A-F]{6}$').hasMatch(normalizeHex(s));
  static Color color(String s, String fallback) => Color(0xFF000000 | int.parse(validHex(s) ? normalizeHex(s) : fallback, radix: 16));
  /// Raw selection for adaptive surfaces; legacy white-ink components keep a safe shade.
  Color get brandPrimary => color(primaryHex, defaultPrimary);
  Color get primary {
    final raw = brandPrimary;
    if (!adaptiveContrast || readablePrimary(primaryHex)) return raw;
    for (var step = 1; step <= 20; step++) {
      final candidate = Color.lerp(raw, Colors.black, step / 20)!;
      if (1.05 / (candidate.computeLuminance() + 0.05) >= 4.5) return candidate;
    }
    return Colors.black;
  }
  Color get secondary => color(secondaryHex, 'F57C00');
  Color get accent => color(accentHex, defaultAccent);
  // Existing white-on-primary components require at least WCAG AA contrast.
  static bool readablePrimary(String s) => validHex(s) && 1.05 / (color(s, defaultPrimary).computeLuminance() + 0.05) >= 4.5;
  String? validate() {
    if (fontPercent < 85 || fontPercent > 120) return 'حجم خط غير صالح';
    if (!periodDays.contains(defaultPeriod)) return 'فترة غير صالحة';
    if (name.trim().isEmpty || name.trim().length > 100) return 'اسم المتجر مطلوب (100 حرف كحد أقصى)';
    if(!['cairo','system'].contains(fontChoice)||!['default','soft','plain'].contains(surfaceChoice))return 'خيار مظهر غير صالح';
    if (receiptTerms.length > 300 || !receiptTemplates.contains(receiptTemplate)) return 'شروط البيع أو قالب الفاتورة غير صالح';
    if(receiptFooter.length>160)return 'رسالة الفاتورة لا تتجاوز 160 حرفاً';
    if(description.length>300||cardRadius<0||cardRadius>32||buttonRadius<0||buttonRadius>32)return 'وصف أو نمط غير صالح';
    if (businessType == 'custom' && customType.trim().isEmpty) return 'أدخل اسم النشاط المخصص';
    if (!validHex(primaryHex) || (!adaptiveContrast && !readablePrimary(primaryHex))) return 'اختر لونًا رئيسيًا صالحًا أو فعّل التباين التكيفي';
    if (!validHex(secondaryHex) || !validHex(accentHex)) return 'أدخل ألوان HEX من ست خانات';
    return null;
  }
}
