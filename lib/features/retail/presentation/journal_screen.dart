import '../../../core/theme/retail_design.dart';
import 'trial_movement_screen.dart';
import 'package:flutter/material.dart';
import '../data/journal_repository.dart';

String _money(Object? value) {
  final n=value as int? ?? 0;
  final absolute=n.abs();
  return '${n<0?'-':''}${absolute ~/ 100}.${(absolute%100).toString().padLeft(2,'0')}';
}

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});
  @override
  State<JournalScreen> createState() => _JournalScreenState();
}
class _JournalScreenState extends State<JournalScreen> {
  final repo=JournalRepository();
  late Future<List<Map<String,Object?>>> totals=repo.movements();
  late Future<List<Map<String,Object?>>> recent=repo.recent();
  DateTimeRange? range;
  late Future<List<Map<String,Object?>>> activity=loadActivity();
  Future<List<Map<String,Object?>>> loadActivity() => repo.period(
    range?.start.toIso8601String().substring(0,10)??'0001-01-01',
    range?.end.toIso8601String().substring(0,10)??'9999-12-31');
  Future<void> pickRange() async {
    final selected=await showDateRangePicker(context:context,firstDate:DateTime(2000),lastDate:DateTime.now(),initialDateRange:range);
    if(selected==null||!mounted)return;
    setState((){range=selected;activity=loadActivity();});
  }
  void refresh()=>setState(() {totals=repo.movements();recent=repo.recent();activity=loadActivity();});
  Widget panel(Future<List<Map<String,Object?>>> source,int kind) => FutureBuilder<List<Map<String,Object?>>>(future:source,builder:(context,s){
    if(s.hasError) return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text('${s.error}'),TextButton(onPressed:refresh,child:const Text('إعادة المحاولة'))]));
    if(!s.hasData) return const RetailStatus.loading();
    final rows=s.data!;
    return ListView.builder(padding:const EdgeInsets.all(16),itemCount:rows.length+2,itemBuilder:(context,i){
      if(i==0) return const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('حركات مرحلة بعد الترقية فقط. لا تشمل أرصدة افتتاحية أو جميع العمليات القديمة، ولا تمثل ميزان مراجعة أو قائمة دخل كاملة. الحركات اليدوية غير المصنفة تحتاج مراجعة محاسبية.')));
      if(i==rows.length+1) return rows.isEmpty?const RetailStatus.empty(message: 'لا توجد حركات مرحلة'):const SizedBox(height:16);
      final r=rows[i-1];
      if(kind==2){
        final net=(r['sales_minor'] as int)-(r['returns_minor'] as int)-(r['cost_minor'] as int)-(r['expense_minor'] as int)+(r['gain_minor'] as int);
        return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('${r['currency']}',style:Theme.of(context).textTheme.titleLarge),
          _line('المبيعات المرحلة',r['sales_minor']),_line('مرتجعات البيع',r['returns_minor']),_line('تكلفة المبيعات',r['cost_minor']),_line('المصروفات وخسائر المخزون',r['expense_minor']),_line('زيادة الجرد',r['gain_minor']),_line('صافي الضريبة المرحلة (ليست إيراداً)',r['tax_minor']),const Divider(),_line('نتيجة الحركات المصنفة فقط',net),_line('صافي الحساب المعلق (غير مصنف)',r['unclassified_minor']),
        ])));
      }
      if(kind==0){
        final net=(r['debit_minor'] as int)-(r['credit_minor'] as int);
        return Card(child:ListTile(title:Text('${r['account']} • ${r['currency']}'),subtitle:Text('مدين: ${_money(r['debit_minor'])}\nدائن: ${_money(r['credit_minor'])}\nصافي الحركة (مدين - دائن): ${_money(net)}'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>_AccountScreen(currency:r['currency'] as String,account:r['account'] as String)))));
      }
      return Card(child:ListTile(title:Text('${r['source_type']} #${r['source_id']}'),subtitle:Text('${r['business_date']} • ${r['currency']} • مجموع مبالغ القيد'),trailing:Text(_money(r['amount_minor']))));
    });
  });
  Widget _line(String title,Object? value)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(children:[Expanded(child:Text(title)),Flexible(child:Text(_money(value),textAlign:TextAlign.end))]));
  @override Widget build(BuildContext context)=>DefaultTabController(length:3,child:Scaffold(appBar:AppBar(title:const RetailLabel('دفتر الحركات المحاسبية', 'Journal movements'),actions:[IconButton(tooltip:'ميزان الحركات المرحلة',icon:const Icon(Icons.balance),onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const TrialMovementScreen()))),IconButton(tooltip:'تحديث',onPressed:refresh,icon:const Icon(Icons.refresh))],bottom:const TabBar(tabs:[Tab(text:'الحسابات'),Tab(text:'القيود'),Tab(text:'النتيجة')])),body:TabBarView(children:[panel(totals,0),panel(recent,1),Column(children:[Wrap(spacing:8,children:[TextButton.icon(onPressed:pickRange,icon:const Icon(Icons.date_range),label:Text(range==null?'جميع الفترات':'${range!.start.toIso8601String().substring(0,10)} — ${range!.end.toIso8601String().substring(0,10)}')),if(range!=null)TextButton(onPressed:()=>setState((){range=null;activity=loadActivity();}),child:const Text('إلغاء التصفية'))]),Expanded(child:panel(activity,2))]) ])));
}

class _AccountScreen extends StatefulWidget {
  final String currency,account;
  const _AccountScreen({required this.currency,required this.account});
  @override State<_AccountScreen> createState()=>_AccountScreenState();
}
class _AccountScreenState extends State<_AccountScreen>{
  final repo=JournalRepository();
  int offset=0;
  late Future<List<Map<String,Object?>>> rows=load();
  Future<List<Map<String,Object?>>> load()=>repo.accountEntries(widget.currency,widget.account,offset:offset);
  void page(int value)=>setState((){offset=value;rows=load();});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('${widget.account} • ${widget.currency}')),body:FutureBuilder<List<Map<String,Object?>>>(future:rows,builder:(context,s){
    if(s.hasError)return RetailStatus.error(message: '${s.error}');
    if(!s.hasData)return const RetailStatus.loading();
    final values=s.data!;
    return Column(children:[const Padding(padding:EdgeInsets.all(12),child:Text('كشف الحركات المرحلة فقط؛ لا رصيد افتتاحي.')),Expanded(child:values.isEmpty?const RetailStatus.empty(message: 'لا توجد حركات'):ListView.builder(itemCount:values.length,itemBuilder:(context,i){final r=values[i];return ListTile(title:Text('${r['source_type']} #${r['source_id']}'),subtitle:Text('${r['business_date']} • ${r['counter_account']}\nمدين ${_money(r['debit_minor'])} • دائن ${_money(r['credit_minor'])}'));})),SafeArea(top:false,child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[TextButton(onPressed:offset==0?null:()=>page(offset-100),child:const Text('السابق')),Text('${offset~/100+1}'),TextButton(onPressed:values.length<100?null:()=>page(offset+100),child:const Text('التالي'))]))]);
  }));
}
