import '../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/refund_repository.dart';
import 'retail_screens.dart';

class RefundScreen extends StatefulWidget {
  final int saleId;
  const RefundScreen({super.key,required this.saleId});
  @override State<RefundScreen> createState()=>_RefundScreenState();
}
class _RefundScreenState extends State<RefundScreen>{
  final repo=RefundRepository();
  late final future=repo.lines(widget.saleId);
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const RetailLabel('مرتجع فاتورة', 'Invoice return')),body:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();final rows=s.data!;final available=rows.where((r)=>(r['remaining'] as int)>0).toList();String key(Map<String,Object?> r)=>'${r['id']} | ${r['item_name']}';return ListView(padding:const EdgeInsets.all(16),children:[const Text('سيعاد المخزون في معاملة واحدة. في البيع الآجل يُخفض الدين أولاً ثم يعاد المقبوض المتاح من وسائل الدفع الأصلية. لا تتغير قيمة الفاتورة الأصلية. يُحتسب المرتجع من صافي السطر بعد الخصم مع نصيبه من الضريبة، وليس سعر الوحدة وحده.'),for(final r in rows)ListTile(title:Text('${r['item_name']}'),subtitle:Text('المتاح للإرجاع: ${r['remaining']} • سعر الوحدة: ${r['unit_price']}')),if(available.isNotEmpty)FilledButton(onPressed:()async{final request=const Uuid().v4();if(await retailForm(context,'تأكيد مرتجع مالي',{'السبب':'',for(final r in available)key(r):'0'},(v)async{await repo.refund(saleId:widget.saleId,requestId:request,reason:v['السبب']!,quantities:{for(final r in available)r['id'] as int:int.parse(v[key(r)]!)});})){if(!context.mounted)return;Navigator.pop(context,true);}},child:const Text('اختيار الكميات وإرجاع المبلغ')),if(available.isEmpty)const Text('لا توجد كميات قابلة للإرجاع')]);}));
}
class RefundHistoryScreen extends StatelessWidget{const RefundHistoryScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const RetailLabel('سجل المرتجعات', 'Return history')),body:FutureBuilder<List<Map<String,Object?>>>(future:RefundRepository().history(),builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();if(s.data!.isEmpty)return const RetailStatus.empty(message: 'لا توجد مرتجعات جديدة');return ListView(children:[for(final r in s.data!)ListTile(title:Text('${r['invoice_number']} • ${(r['amount_minor'] as int)/100} ${r['currency']}'),subtitle:Text('${r['return_date']} • ${r['reason']}'))]);}));}
