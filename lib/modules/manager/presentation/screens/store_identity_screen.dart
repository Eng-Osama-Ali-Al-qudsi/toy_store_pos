import '../../../../core/theme/appearance_picker.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/store/receipt_presentation.dart';
import '../../../../shared/screens/receipt_preview_screen.dart';
import '../../../../core/theme/retail_design.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/store/store_profile.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../core/store/business_preset.dart';
import '../../../../core/store/brand_logo.dart';
import '../../../../core/database/database_helper.dart';

class StoreIdentityScreen extends StatefulWidget {
  const StoreIdentityScreen({super.key});
  static const scrollKey = ValueKey('store_identity.scroll');
  static const receiptFooterFieldKey = ValueKey('store_identity.receipt_footer');
  static const receiptFooterPreviewKey = ValueKey('store_identity.receipt_preview');
  static const receiptFooterResetKey = ValueKey('store_identity.receipt_reset');
  static const cancelKey = ValueKey('store_identity.cancel');
  @override
  State<StoreIdentityScreen> createState() => _StoreIdentityScreenState();
}

class _StoreIdentityScreenState extends State<StoreIdentityScreen> {
  late final Map<String, TextEditingController> fields;
  late String type, logo, originalLogo;
  bool busy = false, suggestions = false;
  String? error;
  final Set<String> staged = {};
  @override
  void initState() {
    super.initState();
    final p = context.read<StoreProvider>().profile;
    type = p.businessType; logo = originalLogo = p.logoPath;
    fields = {for (final entry in p.toSettings().entries) entry.key: TextEditingController(text: entry.value)};
  }
  StoreProfile get draft => StoreProfile.fromSettings({for (final entry in fields.entries) entry.key: entry.value.text, 'business_type': type, 'brand_logo': logo});
  @override
  void dispose() {
    for (final controller in fields.values) { controller.dispose(); }
    for (final path in staged) { if (path != originalLogo) File(path).delete().catchError((Object e) => File(path)); }
    super.dispose();
  }
  Future<void> pick() async {
    setState(() {busy = true; error = null;});
    try {
      final path = await LogoFiles.pick();
      if (path != null) {
        if (!mounted) { await File(path).delete(); return; }
        setState(() {logo = path; staged.add(path);});
      }
    } catch (e) { if (mounted) setState(() => error = 'تعذر اختيار الشعار: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> save() async {
    if (busy) return;
    if (fields['store_name']!.text.trim().isEmpty) {setState(() => error = 'أدخل اسم المتجر'); return;}
    final p = draft;
    final validation = p.validate();
    if (validation != null) {setState(() => error = validation); return;}
    setState(() {busy = true; error = null;});
    try {
      await context.read<StoreProvider>().save(p, suggestCategories: suggestions);
      staged.remove(logo);
      // Keep earlier logos for rollback/backup; no destructive asset cleanup.
      if (mounted) { setState(() => busy = false); Navigator.pop(context, true); }
    } catch (e) {if (mounted) setState(() => error = 'تعذر الحفظ: $e');}
    finally {if (mounted) setState(() => busy = false);}
  }
  Widget field(String key, String label, {Key? widgetKey}) => Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(key: widgetKey, controller: fields[key], enabled: !busy, decoration: InputDecoration(labelText: label), onChanged: (_) => setState(() {})));
  void palette(String primary, String secondary, String accent) => setState(() {fields['brand_primary']!.text = primary; fields['brand_secondary']!.text = secondary; fields['brand_accent']!.text = accent;});
  // Presets include colors, surface, and component shapes; store name/logo are untouched.
  static const palettes = [
    ['زمردي','Emerald Green','167346','D0A044','1565C0','soft','16','12'],
    ['كحلي','Midnight Navy','243B55','C78D42','147D92','soft','16','12'],
    ['ذهبي','Luxury Gold','70551D','D3B16B','334155','plain','12','8'],
    ['محيطي','Ocean Blue','1565C0','0F766E','3A83B9','soft','20','12'],
    ['رمادي','Modern Gray','475569','78909C','1565C0','plain','12','8'],
    ['بنفسجي','Royal Purple','5B347D','BF8267','266C73','soft','20','16'],
    ['عاجي','Minimal Ivory','E9DFC8','805C36','5E7166','plain','12','8'],
    ['جرافيت','Graphite','202831','64748B','0F766E','default','8','8'],
    ['رملي','Soft Sand','E8D5B8','926B42','47756B','soft','20','16'],
    ['قطبي','Arctic Blue','D9EDF5','236784','475569','plain','16','12'],
    ['ترابي','Warm Earth','765139','BD8B64','46765B','soft','16','12'],
    ['داكن فاخر','Premium Dark','111827','BFA36B','0F766E','default','20','12'],
  ];
  void applyPreset(List<String> preset) => setState(() {
    fields['brand_primary']!.text = preset[2]; fields['brand_secondary']!.text = preset[3]; fields['brand_accent']!.text = preset[4];
    fields['brand_surface']!.text = preset[5]; fields['brand_card_radius']!.text = preset[6]; fields['brand_button_radius']!.text = preset[7];
    fields['brand_adaptive_contrast']!.text = '1';
  });
  Widget colorTile(String key, String title, Color color) => Card(child: ListTile(
    leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).colorScheme.outline))),
    title: Text(title), subtitle: Text('#${AppearancePicker.hex(color)}'), trailing: const Icon(Icons.palette_outlined),
    onTap: busy ? null : () async {
      final selected = await showDialog<String>(context: context, builder: (_) => AppearancePicker(initial: color));
      if (!mounted || selected == null) return;
      setState(() {fields[key]!.text = selected; if (key == 'brand_primary' && !StoreProfile.readablePrimary(selected)) fields['brand_adaptive_contrast']!.text = '1';});
    },
  ));
  Widget appearanceSample(StoreProfile p, bool dark) {
    final surface = p.background(dark);
    final fill = p.adaptiveContrast ? p.brandPrimary : p.primary;
    return Container(width: 144, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(p.cardRadius.toDouble()), border: Border.all(color: Theme.of(context).colorScheme.outline)), child: Column(children: [
      Text(dark ? RetailDesign.tr(context, 'داكن', 'Dark') : RetailDesign.tr(context, 'فاتح', 'Light'), style: TextStyle(color: RetailDesign.inkOn(surface), fontSize: 12 * p.fontScale)),
      const SizedBox(height: 8), Icon(Icons.storefront_outlined,color:RetailDesign.readableOn(p.primary,surface)),
      Text(RetailDesign.tr(context,'إجمالي المبيعات','Sales total'),style:TextStyle(color:RetailDesign.inkOn(surface),fontSize:12*p.fontScale)),
      Text('1,250',style:TextStyle(color:RetailDesign.inkOn(surface),fontSize:18*p.fontScale,fontWeight:FontWeight.bold)),
      const SizedBox(height: 8), Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(p.buttonRadius.toDouble())), child: Text(RetailDesign.tr(context, 'معاينة', 'Preview'), style: TextStyle(color: RetailDesign.inkOn(fill), fontSize: 14 * p.fontScale))),
    ]));
  }
  static const menuLabels={'purchases':'المشتريات','suppliers':'الموردون','customers':'العملاء','expenses':'المصروفات','cashbox':'الخزنة','wallets':'المحافظ','employees':'الموظفون','reports':'التقارير','attendance':'الحضور','settings':'الإعدادات'};
  Future<void> reorderMenu() async {
    final order=draft.orderedMenu;
    final selected = await showDialog<List<String>>(context: context, builder: (ctx) => StatefulBuilder(builder: (dialogContext, change) => AlertDialog(
      title: const Text('ترتيب قائمة المزيد'),
      content: SizedBox(width: 340, height: 320, child: ListView.builder(itemCount: order.length, itemBuilder: (_, index) => ListTile(
        title: Text(menuLabels[order[index]]!),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(tooltip: 'أعلى', icon: const Icon(Icons.arrow_upward), onPressed: index == 0 ? null : () => change(() { final item = order.removeAt(index); order.insert(index - 1, item); })),
          IconButton(tooltip: 'أسفل', icon: const Icon(Icons.arrow_downward), onPressed: index == order.length - 1 ? null : () => change(() { final item = order.removeAt(index); order.insert(index + 1, item); })),
        ]),
      ))),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(dialogContext, order), child: const Text('معاينة الترتيب'))],
    )));
    if(selected!=null&&mounted)setState(()=>fields['manager_menu_order']!.text=selected.join(','));
  }
  Future<void> previewReceipt() async {
    if (busy) return;
    final p = draft;
    setState(() {busy = true; error = null;});
    try {
      final data = await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
      final bold = await rootBundle.load('assets/fonts/NotoNaskhArabic-SemiBold.ttf');
      final appearance = ReceiptPresentation.fromSale(ReceiptPresentation.values(p.toSettings()));
      final bytes = await appearance.logoBytes();
      final doc = pw.Document();
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.roll80, textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: pw.Font.ttf(data), bold: pw.Font.ttf(bold)),
        margin: const pw.EdgeInsets.all(8), build: (_) => pw.Column(children: [
          pw.Text('معاينة تصميم فقط — ليست فاتورة مالية', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 8),
          if (bytes != null) pw.Image(pw.MemoryImage(bytes), width: 45, height: 45),
          pw.Text(p.name, style: pw.TextStyle(fontSize: appearance.headingSize, fontWeight: pw.FontWeight.bold)),
          pw.Text(p.address), pw.Text([p.phone,p.taxNumber].where((v)=>v.isNotEmpty).join(' | ')),
          pw.Divider(), pw.Text('بيانات العميل والمنتجات والضرائب والمدفوعات تظهر هنا عند إصدار البيع'), pw.Divider(),
          pw.Text(appearance.footer, textAlign: pw.TextAlign.center), pw.Text(appearance.terms, textAlign: pw.TextAlign.center),
        ])));
      final pdf = await doc.save();
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptPreviewScreen(bytes: pdf, invoice: 'DESIGN_PREVIEW')));
    } catch (e) {if (mounted) setState(() => error = 'تعذرت معاينة PDF: $e');}
    finally {if (mounted) setState(() => busy = false);}
  }
  @override
  Widget build(BuildContext context) {
    final p = draft;
    final previewColor = p.adaptiveContrast ? p.brandPrimary : p.primary;
    final previewInk = RetailDesign.inkOn(previewColor);
    return PopScope(canPop: !busy, child: Scaffold(appBar: AppBar(title: const Text('هوية المتجر والنشاط')),
      body: SafeArea(child: RetailWorkspace(child: ListView(key: StoreIdentityScreen.scrollKey, padding: const EdgeInsets.all(16), children: [
        Card(color:p.background(Theme.of(context).brightness==Brightness.dark),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(p.cardRadius.toDouble())),child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
          Container(width: 76, height: 76, decoration: BoxDecoration(color: previewColor, borderRadius: BorderRadius.circular(18)),
            child: logo.isEmpty ? Icon(Icons.storefront, color: previewInk, size: 42) : Image.file(File(logo), fit: BoxFit.contain, errorBuilder: (_, __, ___) => Icon(Icons.storefront, color: previewInk))),
          const SizedBox(height: 12), Text(p.name, style: TextStyle(inherit:false,fontFamily:p.fontFamily,fontSize:22*p.fontScale,fontWeight:FontWeight.w600,color:RetailDesign.inkOn(p.background(Theme.of(context).brightness==Brightness.dark))), textAlign: TextAlign.center),
          Text(type == 'custom' ? p.customType : BusinessPreset.byId(type).label),
          if(p.description.isNotEmpty)Text(p.description,textAlign:TextAlign.center,maxLines:3,overflow:TextOverflow.ellipsis),
          const SizedBox(height:8),Container(padding:const EdgeInsets.symmetric(horizontal:20,vertical:10),decoration:BoxDecoration(color:previewColor,borderRadius:BorderRadius.circular(p.buttonRadius.toDouble())),child:Text('معاينة الزر',style:TextStyle(color:previewInk,fontSize:14*p.fontScale))),
          const SizedBox(height: 8), Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final c in [previewColor, p.secondary, p.accent]) Container(width: 42, height: 24, color: c)]),
        ]))),
        Wrap(spacing: 8, children: [OutlinedButton.icon(onPressed: busy ? null : pick, icon: const Icon(Icons.image), label: const Text('اختيار شعار')), TextButton(onPressed: busy ? null : () => setState(() => logo = ''), child: const Text('إزالة الشعار'))]),
        const SizedBox(height: 16),
        Text('الهوية التجارية', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        field('store_name', 'اسم المتجر'),
        field('store_description','وصف المتجر (اختياري)'),
        DropdownButtonFormField<String>(initialValue: type, isExpanded: true, decoration: const InputDecoration(labelText: 'النشاط التجاري'), items: BusinessPreset.all.map((p) => DropdownMenuItem(value: p.id, child: Text(p.label))).toList(), onChanged: busy ? null : (v) => setState(() => type = v!)),
        const SizedBox(height: 12), if (type == 'custom') field('business_custom', 'اسم النشاط المخصص'),
        CheckboxListTile(value: suggestions, onChanged: busy ? null : (v) => setState(() => suggestions = v!), title: const Text('إضافة التصنيفات المقترحة دون حذف القديمة')),
        field('store_phone', 'الهاتف'), field('store_address', 'العنوان'), field('store_tax_number', 'الرقم الضريبي (اختياري)'),
        const SizedBox(height:12), Text('الفواتير — الرسالة الختامية',style:Theme.of(context).textTheme.titleMedium),
        field('receipt_footer','رسالة شكر اختيارية (160 حرفاً)', widgetKey: StoreIdentityScreen.receiptFooterFieldKey),
        Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[const Text('معاينة الرسالة — لا تتغير البيانات المالية'),const Divider(),Text(p.receiptFooter,key:StoreIdentityScreen.receiptFooterPreviewKey,textAlign:TextAlign.center,maxLines:4,overflow:TextOverflow.ellipsis)]))),
        TextButton(key:StoreIdentityScreen.receiptFooterResetKey,onPressed:busy?null:()=>setState(()=>fields['receipt_footer']!.text=StoreProfile.defaultReceiptFooter),child:const Text('استعادة رسالة الفاتورة الافتراضية')),
        field('receipt_terms', 'شروط البيع (300 حرف كحد أقصى)'),
        DropdownButtonFormField<String>(key: ValueKey('receipt_template_${p.receiptTemplate}'), initialValue: p.receiptTemplate, decoration: const InputDecoration(labelText:'قالب الفاتورة (80 مم)'), items: const [DropdownMenuItem(value:'classic',child:Text('كلاسيكي')),DropdownMenuItem(value:'compact',child:Text('عنوان مدمج'))], onChanged: busy ? null : (v)=>setState(()=>fields['receipt_template']!.text=v!)),
        Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[Text(p.name,style:TextStyle(fontSize:p.receiptTemplate=='compact'?16:20,fontWeight:FontWeight.bold),textAlign:TextAlign.center),Text(p.receiptTerms,textAlign:TextAlign.center,maxLines:5,overflow:TextOverflow.ellipsis)]))),
        OutlinedButton.icon(onPressed: busy ? null : previewReceipt, icon: const Icon(Icons.picture_as_pdf_outlined), label: const Text('معاينة قالب PDF قبل الحفظ')),
        TextButton(onPressed: busy ? null : ()=>setState(() {fields['receipt_terms']!.text=StoreProfile.defaultReceiptTerms;fields['receipt_template']!.text='classic';}), child: const Text('استعادة الشروط والقالب الافتراضيين')),
        const SizedBox(height: 16),
        Text('المظهر والخطوط' , style: Theme.of(context).textTheme.titleLarge),
        Text(RetailDesign.tr(context, 'اختر قالبًا أو المس اللون لتعديله', 'Choose a preset or tap a color to edit')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final preset in palettes) ActionChip(avatar: CircleAvatar(backgroundColor: StoreProfile.color(preset[2], StoreProfile.defaultPrimary)), label: Text(RetailDesign.tr(context, preset[0], preset[1]),style:TextStyle(color:RetailDesign.inkOn(Theme.of(context).colorScheme.surface))), onPressed: busy ? null : () => applyPreset(preset)),
        ]),
        SwitchListTile(title: const Text('التباين التكيفي للألوان الفاتحة'), subtitle: const Text('يضبط لون النص تلقائيًا؛ العناصر القديمة تستخدم درجة داكنة آمنة.'), value: p.adaptiveContrast, onChanged: busy ? null : (v) => setState(() => fields['brand_adaptive_contrast']!.text = v ? '1' : '0')),
        colorTile('brand_primary', RetailDesign.tr(context, 'اللون الرئيسي', 'Primary color'), p.brandPrimary),
        colorTile('brand_secondary', RetailDesign.tr(context, 'اللون الثانوي', 'Secondary color'), p.secondary),
        colorTile('brand_accent', RetailDesign.tr(context, 'لون التمييز', 'Accent color'), p.accent),
        ExpansionTile(title: Text(RetailDesign.tr(context, 'إدخال الألوان المتقدم (HEX)', 'Advanced HEX input')), children: [field('brand_primary', 'اللون الرئيسي'), field('brand_secondary', 'اللون الثانوي'), field('brand_accent', 'لون التمييز')]),
        Wrap(spacing: 12, runSpacing: 12, children: [for (final dark in [false, true]) appearanceSample(p, dark)]),
        const SizedBox(height:12),Text('استدارة البطاقات: ${p.cardRadius}'),Slider(value:p.cardRadius.toDouble(),min:0,max:32,divisions:8,onChanged:busy?null:(v)=>setState(()=>fields['brand_card_radius']!.text='${v.round()}')),
        Text('استدارة الأزرار: ${p.buttonRadius}'),Slider(value:p.buttonRadius.toDouble(),min:0,max:32,divisions:8,onChanged:busy?null:(v)=>setState(()=>fields['brand_button_radius']!.text='${v.round()}')),
        TextButton(onPressed: busy ? null : () {palette('2E7D32','F57C00','1565C0'); setState(() {fields['brand_card_radius']!.text='16';fields['brand_button_radius']!.text='12';fields['brand_font']!.text='cairo';fields['brand_font_percent']!.text='100';fields['brand_surface']!.text='default';fields['brand_adaptive_contrast']!.text='0';});}, child: const Text('استعادة المظهر الافتراضي (مع الاحتفاظ بالشعار والبيانات)')),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(key:ValueKey(p.fontChoice),initialValue:p.fontChoice, decoration:const InputDecoration(labelText:'خط الواجهة'),items:const [DropdownMenuItem(value:'cairo',child:Text('Cairo — محلي')),DropdownMenuItem(value:'system',child:Text('خط النظام'))],onChanged:busy?null:(v)=>setState(()=>fields['brand_font']!.text=v!)),
        const SizedBox(height:12),
        Text('حجم خط الواجهة: ${p.fontPercent}%'),
        Slider(key: const ValueKey('store_identity.font_scale'), value: p.fontPercent.toDouble(), min:85, max:120, divisions:7, label:'${p.fontPercent}%', onChanged:busy?null:(v)=>setState(()=>fields['brand_font_percent']!.text='${v.round()}')),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(key:ValueKey(p.surfaceChoice),initialValue:p.surfaceChoice, decoration:const InputDecoration(labelText:'خلفية الواجهة'),items:const [DropdownMenuItem(value:'default',child:Text('افتراضية')),DropdownMenuItem(value:'soft',child:Text('هادئة')),DropdownMenuItem(value:'plain',child:Text('بسيطة'))],onChanged:busy?null:(v)=>setState(()=>fields['brand_surface']!.text=v!)),
        const SizedBox(height: 16),
        Text('التنقل والأقسام', style: Theme.of(context).textTheme.titleLarge),
        ListTile(leading:const Icon(Icons.reorder),title:const Text('ترتيب قائمة المزيد'),subtitle:Text(p.orderedMenu.map((key)=>menuLabels[key]!).join(' • '),maxLines:3,overflow:TextOverflow.ellipsis),onTap:busy?null:reorderMenu),
        const Text('العملة الحالية: ريال يمني (YER). تغيير العملة المحاسبية غير متاح حتى تنفيذ تحويل آمن للأرصدة.'),
        if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 12), FilledButton(onPressed: busy ? null : save, child: Text(busy ? 'جاري التنفيذ…' : 'حفظ الهوية')),
        TextButton(key: StoreIdentityScreen.cancelKey, onPressed: busy ? null : () => Navigator.pop(context), child: const Text('إلغاء')),
      ])))));
  }
}

class StoreCategoriesScreen extends StatefulWidget {
  const StoreCategoriesScreen({super.key});
  @override
  State<StoreCategoriesScreen> createState() => _StoreCategoriesScreenState();
}
class _StoreCategoriesScreenState extends State<StoreCategoriesScreen> {
  final controller = TextEditingController();
  List<Map<String, Object?>> rows = [];
  bool busy = true;
  String? error;
  @override
  void initState() {super.initState(); load();}
  Future<void> load() async {
    try {
      final db = await DatabaseHelper.instance.database;
      await StoreProvider.requireManager(db);
      final data = await db.query('categories', orderBy: 'name');
      if (mounted) setState(() {rows = data; busy = false;});
    } catch (e) {if (mounted) setState(() {error = e.toString(); busy = false;});}
  }
  Future<void> add() async {
    if (busy) return;
    setState(() {busy = true; error = null;});
    try {await context.read<StoreProvider>().addCategory(controller.text); if(!mounted)return; controller.clear(); await load();}
    catch (e) {if (mounted) setState(() {error = 'تعذر الإضافة: $e'; busy = false;});}
  }
  Future<void> edit(Map<String, Object?> row) async {
    final name = TextEditingController(text: row['name'].toString());
    bool active = row['is_active'] == 1;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, change) => AlertDialog(title: const Text('تعديل التصنيف'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), SwitchListTile(title: const Text('نشط'), value: active, onChanged: (v) => change(() => active = v))]), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ'))])));
    final value = name.text; name.dispose();
    if (confirmed != true || !mounted) return;
    setState(() {busy = true; error = null;});
    try {await context.read<StoreProvider>().updateCategory(row['id'] as int, value, active); await load();}
    catch (e) {if (mounted) setState(() {busy = false; error = e.toString();});}
  }
  @override
  void dispose() {controller.dispose(); super.dispose();}
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تصنيفات المنتجات')), body: SafeArea(child: Column(children: [
    Padding(padding: const EdgeInsets.all(16), child: Row(children: [Expanded(child: TextField(controller: controller, enabled: !busy, decoration: const InputDecoration(labelText: 'تصنيف جديد'))), IconButton(onPressed: busy ? null : add, icon: const Icon(Icons.add_circle_outline))])),
    if (busy) const LinearProgressIndicator(), if (error != null) Text(error!),
    Expanded(child: ListView.builder(itemCount: rows.length, itemBuilder: (_, i) => ListTile(leading: const Icon(Icons.category_outlined), title: Text(rows[i]['name'].toString()), subtitle: Text(rows[i]['is_active'] == 1 ? 'نشط' : 'غير نشط'), trailing: IconButton(icon: const Icon(Icons.edit_outlined), onPressed: busy ? null : () => edit(rows[i]))))),
  ])));
}
