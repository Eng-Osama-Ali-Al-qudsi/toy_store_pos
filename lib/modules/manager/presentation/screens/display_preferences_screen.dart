import 'package:flutter/material.dart';
import '../../../../core/theme/retail_design.dart';
import 'package:provider/provider.dart';
import '../../../../core/store/store_profile.dart';
import '../../../../core/store/store_provider.dart';

class DisplayPreferencesScreen extends StatefulWidget {
  const DisplayPreferencesScreen({super.key});
  static const scrollKey = ValueKey('display.scroll');
  static const metricsSectionKey = ValueKey('display.metrics');
  static const cancelKey = ValueKey('display.cancel');
  static ValueKey<String> metricPreviewKey(String id) =>
      ValueKey('display.preview.metric.$id');
  static ValueKey<String> metricToggleKey(String id) =>
      ValueKey('display.toggle.metric.$id');
  @override
  State<DisplayPreferencesScreen> createState() => _DisplayPreferencesScreenState();
}

class _DisplayPreferencesScreenState extends State<DisplayPreferencesScreen> {
  late List<String> metrics, shortcuts, menu;
  late Set<String> hiddenMetrics, hiddenMenu, hiddenShortcuts;
  late bool trend;
  late int period;
  bool busy = false;
  String? error;
  static const labels = {'sales':'المبيعات','invoices':'الفواتير','profit':'الأرباح','expenses':'المصروفات','cashbox':'الخزنة','wallets':'المحافظ','inventory':'المخزون','receivables':'مديونيات العملاء الجديدة','purchases':'المشتريات','suppliers':'الموردون','customers':'العملاء','employees':'الموظفون','reports':'التقارير','attendance':'الحضور','settings':'الإعدادات'};
  static const englishLabels = {'sales':'Sales','invoices':'Invoices','profit':'Profit','expenses':'Expenses','cashbox':'Cashbox','wallets':'Wallets','inventory':'Inventory','receivables':'Customer receivables','purchases':'Purchases','suppliers':'Suppliers','customers':'Customers','employees':'Employees','reports':'Reports','attendance':'Attendance','settings':'Settings'};
  String label(String key) => RetailDesign.tr(context, labels[key]!, englishLabels[key]!);
  Widget preview(String key, {bool shortcut = false}) {
    final scheme = Theme.of(context).colorScheme;
    final fill = scheme.surface;
    final ink = RetailDesign.inkOn(fill);
    return Chip(
      key: shortcut ? null : DisplayPreferencesScreen.metricPreviewKey(key),
      backgroundColor: fill, labelStyle: TextStyle(color: ink),
      avatar: shortcut ? Icon(Icons.shortcut, size: 16, color: ink) : null,
      label: Text(label(key),style:TextStyle(color:ink)));
  }
  @override
  void initState() {
    super.initState();
    final p = context.read<StoreProvider>().profile;
    metrics = StoreProfile.orderedKeys(p.dashboardOrder, StoreProfile.metricKeys);
    shortcuts = StoreProfile.orderedKeys(p.shortcutOrder, StoreProfile.menuKeys);
    menu = p.orderedMenu;
    hiddenMetrics = p.hiddenMetrics.split(',').toSet();
    hiddenMenu = p.hiddenMenu.split(',').toSet();
    hiddenShortcuts = p.hiddenShortcuts.split(',').toSet();
    trend = p.showTrend;
    period = p.defaultPeriod;
  }
  void move(List<String> list, int from, int to) => setState(() {final key = list.removeAt(from); list.insert(to,key);});
  Widget order(String title,List<String> keys,{Set<String>? hidden,List<String>? allowed, bool metricSection = false}) => Card(child:ExpansionTile(
    key: metricSection ? DisplayPreferencesScreen.metricsSectionKey : null,
    title:Text(title),children:[
    for(var i=0;i<keys.length;i++) ListTile(
      leading: hidden != null && (allowed==null||allowed.contains(keys[i])) ? Checkbox(key: metricSection ? DisplayPreferencesScreen.metricToggleKey(keys[i]) : null, value:!hidden.contains(keys[i]),onChanged:busy?null:(v)=>setState(() {if(v==true){hidden.remove(keys[i]);}else{hidden.add(keys[i]);}})) : null,
      title:Text(label(keys[i])), trailing:Row(mainAxisSize:MainAxisSize.min,children:[
        IconButton(tooltip:'أعلى',onPressed:busy||i==0?null:()=>move(keys,i,i-1),icon:const Icon(Icons.keyboard_arrow_up)),
        IconButton(tooltip:'أسفل',onPressed:busy||i==keys.length-1?null:()=>move(keys,i,i+1),icon:const Icon(Icons.keyboard_arrow_down)),
      ])),
  ]));
  Future<void> save() async {
    if(busy)return;
    setState((){busy=true;error=null;});
    final provider=context.read<StoreProvider>();
    try {
      await provider.saveDisplayPreferences(StoreProfile.fromSettings({...provider.profile.toSettings(),
        'manager_menu_order':menu.join(','),'manager_hidden_menu':hiddenMenu.join(','),
        'dashboard_order':metrics.join(','),'dashboard_hidden':hiddenMetrics.join(','),
        'dashboard_shortcuts':shortcuts.join(','),'dashboard_shortcuts_hidden':hiddenShortcuts.join(','),'dashboard_trend':trend?'1':'0','dashboard_period':'$period',
      }));
      if(mounted){setState(()=>busy=false);Navigator.pop(context,true);}
    } catch(e) {if(mounted)setState(()=>error='$e');}
    finally {if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context) => PopScope(canPop:!busy,child:Scaffold(appBar:AppBar(title:Text(RetailDesign.tr(context, 'تخصيص العرض والتنقل', 'Display and navigation'))),body:SafeArea(child:RetailList(key: DisplayPreferencesScreen.scrollKey, padding:const EdgeInsets.all(16),children:[
    Text(RetailDesign.tr(context, 'معاينة ترتيب المؤشرات', 'Metric order preview'),style:Theme.of(context).textTheme.titleLarge),
    Wrap(spacing:8,runSpacing:8,children:[for(final k in metrics.where((k)=>!hiddenMetrics.contains(k))) preview(k)]),
    const SizedBox(height:12),
    order(RetailDesign.tr(context, 'بطاقات لوحة التحكم', 'Dashboard cards'),metrics,hidden:hiddenMetrics,metricSection:true),
    order(RetailDesign.tr(context, 'ترتيب وإظهار الاختصارات', 'Shortcut order and visibility'),shortcuts,hidden:hiddenShortcuts),
    order(RetailDesign.tr(context, 'الأقسام الاختيارية وترتيب القائمة', 'Optional sections and menu order'),menu,hidden:hiddenMenu,allowed:StoreProfile.optionalMenuKeys),
    Text(RetailDesign.tr(context, 'معاينة الاختصارات الظاهرة', 'Visible shortcut preview'),style:Theme.of(context).textTheme.titleMedium),
    Wrap(spacing:8,runSpacing:8,children:[for(final k in shortcuts.where((k)=>!hiddenShortcuts.contains(k)&&(!StoreProfile.optionalMenuKeys.contains(k)||!hiddenMenu.contains(k)))) preview(k, shortcut: true)]),
    const SizedBox(height:12),
    const Padding(padding:EdgeInsets.all(12),child:Text('إخفاء العملاء أو الحضور يخفي الاختصار للمدير فقط. لا يحذف البيانات ولا يعدّل الصلاحيات. يمكن إظهارهما من هنا.')),
    SwitchListTile(title:Text(RetailDesign.tr(context, 'عرض اتجاه المبيعات والمقارنة', 'Sales trend and comparison')),value:trend,onChanged:busy?null:(v)=>setState(()=>trend=v)),
    DropdownButtonFormField<int>(key:ValueKey(period),initialValue:period,decoration:const InputDecoration(labelText:'الفترة عند فتح اللوحة'),items:[for(final d in StoreProfile.periodDays)DropdownMenuItem(value:d,child:Text('$d يوم'))],onChanged:busy?null:(v)=>setState(()=>period=v!)),
    const SizedBox(height:16),
    OutlinedButton(onPressed:busy?null:()=>setState((){metrics=[...StoreProfile.metricKeys];shortcuts=[...StoreProfile.menuKeys];menu=[...StoreProfile.menuKeys];hiddenMetrics.clear();hiddenMenu.clear();hiddenShortcuts.clear();trend=true;period=1;}),child:Text(RetailDesign.tr(context, 'إعادة ترتيب العرض الافتراضي', 'Reset display defaults'))),
    if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
    FilledButton(onPressed:busy?null:save,child:Text(busy?'جارٍ الحفظ':'حفظ التخصيص')),
    TextButton(key: DisplayPreferencesScreen.cancelKey, onPressed:busy?null:()=>Navigator.pop(context),child:Text(RetailDesign.tr(context, 'إلغاء', 'Cancel'))),
  ]))));
}
