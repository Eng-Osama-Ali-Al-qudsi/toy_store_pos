import '../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../data/journal_repository.dart';

class TrialMovementScreen extends StatefulWidget {
  const TrialMovementScreen({super.key});
  @override State<TrialMovementScreen> createState()=>_TrialMovementScreenState();
}
class _TrialMovementScreenState extends State<TrialMovementScreen> {
  final repo=JournalRepository();
  DateTimeRange? range;
  late Future<List<Map<String,Object?>>> rows=load();
  Future<List<Map<String,Object?>>> load()=>repo.trialMovements(range?.start.toIso8601String().substring(0,10)??'0001-01-01',range?.end.toIso8601String().substring(0,10)??'9999-12-31');
  String money(int n)=>'${n~/100}.${(n%100).toString().padLeft(2,'0')}';
  Future<void> dates() async {
    final chosen=await showDateRangePicker(context:context,firstDate:DateTime(2000),lastDate:DateTime.now(),initialDateRange:range);
    if(chosen!=null&&mounted)setState((){range=chosen;rows=load();});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const RetailLabel('ميزان الحركات المرحلة', 'Posted movements balance')),body:SafeArea(child:Column(children:[
    const Padding(padding:EdgeInsets.all(16),child:Text('تقرير الحركات المرحلة فقط، دون أرصدة افتتاحية أو قيود تاريخية غير مرحلة. ليس ميزان مراجعة شاملًا. لا تُجمع العملات المختلفة.')),
    Wrap(spacing:8,children:[OutlinedButton.icon(onPressed:dates,icon:const Icon(Icons.date_range),label:Text(range==null?'كل الفترات':'${range!.start.toIso8601String().substring(0,10)} — ${range!.end.toIso8601String().substring(0,10)}')),TextButton(onPressed:()=>setState((){range=null;rows=load();}),child:const Text('إلغاء التصفية'))]),
    Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:rows,builder:(context,s){
      if(s.hasError)return RetailStatus.error(message: '${s.error}');
      if(!s.hasData)return const RetailStatus.loading();
      final entries=s.data!;
      if(entries.isEmpty)return const RetailStatus.empty(message: 'لا توجد قيود في الفترة');
      final currencies=entries.map((r)=>r['currency'] as String).toSet();
      return ListView(padding:const EdgeInsets.all(12),children:[for(final currency in currencies)...[
        Builder(builder:(context){final group=entries.where((r)=>r['currency']==currency);final debit=group.fold<int>(0,(n,r)=>n+(r['debit_minor'] as int));final credit=group.fold<int>(0,(n,r)=>n+(r['credit_minor'] as int));return Card(child:ListTile(title:Text('$currency — ${debit==credit?'متوازن':'غير متوازن'}'),subtitle:Text('إجمالي مدين ${money(debit)} • دائن ${money(credit)}')));}),
        for(final row in entries.where((r)=>r['currency']==currency))Card(child:ListTile(title:Text('${row['account']}'),subtitle:Text('مدين ${money(row['debit_minor'] as int)} • دائن ${money(row['credit_minor'] as int)}\nصافي مدين ${money(row['net_debit_minor'] as int)} • صافي دائن ${money(row['net_credit_minor'] as int)}'))),
      ]]);
    })),
  ])));
}
