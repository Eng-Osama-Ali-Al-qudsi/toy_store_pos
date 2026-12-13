import '../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../data/reconciliation_repository.dart';

class ReconciliationScreen extends StatefulWidget {
  const ReconciliationScreen({super.key});
  @override State<ReconciliationScreen> createState()=>_ReconciliationState();
}
class _ReconciliationState extends State<ReconciliationScreen>{
  final repo=ReconciliationRepository();late Future<List<Map<String,Object?>>> checks=repo.checks();late Future<List<Map<String,Object?>>> audit=repo.audit();
  void refresh()=>setState((){checks=repo.checks();audit=repo.audit();});
  Widget rows(Future<List<Map<String,Object?>>> source,bool logs)=>FutureBuilder<List<Map<String,Object?>>>(future:source,builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();if(s.data!.isEmpty)return const RetailStatus.empty(message: 'لا توجد بيانات');return ListView.builder(padding:const EdgeInsets.all(12),itemCount:s.data!.length+1,itemBuilder:(_,i){if(i==0)return Padding(padding:const EdgeInsets.all(8),child:Text(logs?'آخر 200 عملية مسجلة؛ لا يمثل كل العمليات القديمة.':'مراجعة للقراءة فقط. الأعداد تشير إلى السجلات التي تحتاج مراجعة وليست أرصدة أو قيودًا محاسبية. لا تعدل القيم التاريخية تلقائيًا.'));final r=s.data![i-1];return Card(child:logs?ListTile(title:Text('${r['entity_type']} • ${r['action']}'),subtitle:Text('${r['full_name']??'—'} • ${r['created_at']}'),trailing:Text('#${r['entity_id']??'—'}')):ListTile(title:Text('${r['label']}'),trailing:Text('${r['count']}',style:Theme.of(context).textTheme.titleLarge)));});});
  @override Widget build(BuildContext context)=>DefaultTabController(length:2,child:Scaffold(appBar:AppBar(title:const RetailLabel('مراجعة البيانات والتدقيق', 'Reconciliation and audit'),actions:[IconButton(onPressed:refresh,icon:const Icon(Icons.refresh))],bottom:const TabBar(tabs:[Tab(text:'المطابقة'),Tab(text:'سجل التدقيق')])),body:TabBarView(children:[rows(checks,false),rows(audit,true)])));
}
