import '../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../data/batch_repository.dart';
import 'retail_screens.dart';

class BatchScreen extends StatefulWidget {
  final int productId;
  const BatchScreen({super.key,required this.productId});
  @override State<BatchScreen> createState()=>_BatchScreenState();
}
class _BatchScreenState extends State<BatchScreen>{
  final repo=BatchRepository();
  late Future<bool> enabled=repo.enabled(widget.productId);
  late Future<List<Map<String,Object?>>> rows=repo.batches(widget.productId);
  bool busy=false;
  void refresh()=>setState((){enabled=repo.enabled(widget.productId);rows=repo.batches(widget.productId);});
  Future<void> enable()async{
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('تفعيل تتبع الدفعات'),content:const Text('للمنتج الجديد بمخزون صفر فقط. بعد التفعيل يلزم إدخال الدفعة وتاريخ الصلاحية في المشتريات. لا يمكن تعديل إجمالي الكمية مباشرة.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const RetailLabel('إلغاء', 'Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('تفعيل'))]));
    if(ok!=true||!mounted)return;
    setState(()=>busy=true);
    try{await repo.enable(widget.productId);if(mounted)refresh();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الدفعات والصلاحية')),body:FutureBuilder<bool>(future:enabled,builder:(context,s){
    if(s.hasError)return RetailStatus.error(message: '${s.error}');
    if(!s.hasData)return const RetailStatus.loading();
    if(!s.data!)return Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('تتبّع اختياري للمنتجات الجديدة. ترتيب البيع حسب أقرب صلاحية، مع منع بيع الدفعات المنتهية.'),const SizedBox(height:16),FilledButton(onPressed:busy?null:enable,child:const Text('تفعيل الدفعات'))]));
    return FutureBuilder<List<Map<String,Object?>>>(future:rows,builder:(context,r){if(r.hasError)return RetailStatus.error(message: '${r.error}');if(!r.hasData)return const RetailStatus.loading();if(r.data!.isEmpty)return const RetailStatus.empty(message: 'لا توجد دفعات؛ سجّل أمر شراء أولاً');return ListView.builder(padding:const EdgeInsets.all(12),itemCount:r.data!.length,itemBuilder:(context,i){final b=r.data![i];final expired=(b['expires_on'] as String).compareTo(BatchRepository.today())<0;return Card(child:ListTile(title:Text('${b['lot_number']} • ${b['remaining_quantity']}'),subtitle:Text('الصلاحية: ${b['expires_on']}${expired?' — منتهية':''}'),trailing:(b['remaining_quantity'] as int)==0?null:IconButton(tooltip:'إتلاف / فقد',icon:const Icon(Icons.delete_outline),onPressed:()async{if(await retailForm(context,'إتلاف أو فقد كمية من الدفعة',{'الكمية':'','السبب':''},(v)=>repo.discard(b['id'] as int,int.parse(v['الكمية']!),v['السبب']!))&&mounted)refresh();})));});});
  }));
}
class ExpiringBatchesScreen extends StatelessWidget{
  const ExpiringBatchesScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('تنبيه الصلاحية — 30 يومًا')),body:FutureBuilder<List<Map<String,Object?>>>(future:BatchRepository().expiring(),builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();if(s.data!.isEmpty)return const RetailStatus.empty(message: 'لا توجد دفعات منتهية أو قريبة الانتهاء');return ListView.builder(itemCount:s.data!.length,itemBuilder:(context,i){final b=s.data![i];return ListTile(title:Text('${b['name']} • ${b['lot_number']}'),subtitle:Text('الصلاحية ${b['expires_on']} • الكمية ${b['remaining_quantity']}'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BatchScreen(productId:b['product_id'] as int))));});}));
}
