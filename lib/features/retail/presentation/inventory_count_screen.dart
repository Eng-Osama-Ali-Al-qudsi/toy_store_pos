import '../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../data/inventory_count_repository.dart';
import '../data/retail_repository.dart';
import 'retail_screens.dart';

class InventoryCountScreen extends StatefulWidget {
  const InventoryCountScreen({super.key});
  @override State<InventoryCountScreen> createState()=>_InventoryCountState();
}
class _InventoryCountState extends State<InventoryCountScreen>{
  final repo=InventoryCountRepository();int rev=0;
  void refresh(){if(mounted)setState(()=>rev++);}
  Future<void> start() async {
    try{final d=await RetailRepository().db.database;final cats=await d.query('categories',where:'is_active=1',orderBy:'name');if(!mounted)return;
      final choices=['كل المنتجات',for(final c in cats)'${c['id']} | ${c['name']}'];
      if(await retailForm(context,'جلسة جرد جديدة',{'النطاق':choices.first,'ملاحظات':''},(v)async{await repo.start(categoryId:int.tryParse(v['النطاق']!.split(' | ').first),notes:v['ملاحظات']!);},choices:{'النطاق':choices}))refresh();
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const RetailLabel('جلسات الجرد', 'Stock count sessions')),floatingActionButton:FloatingActionButton(onPressed:start,child:const Icon(Icons.add)),body:FutureBuilder<List<Map<String,Object?>>>(key:ValueKey(rev),future:repo.counts(),builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();if(s.data!.isEmpty)return const RetailStatus.empty(message: 'لا توجد جلسات. أنشئ جردًا من زر الإضافة.');return ListView.builder(itemCount:s.data!.length,itemBuilder:(_,i){final row=s.data![i];return ListTile(title:Text('جرد #${row['id']} • ${row['status']}'),subtitle:Text('${row['count_date']} | ${row['notes']??''}'),trailing:const Icon(Icons.chevron_right),onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>_CountDetail(id:row['id'] as int,open:row['status']=='in_progress')));refresh();});});}));
}
class _CountDetail extends StatefulWidget{final int id;final bool open;const _CountDetail({required this.id,required this.open});@override State<_CountDetail> createState()=>_CountDetailState();}
class _CountDetailState extends State<_CountDetail>{final repo=InventoryCountRepository();int rev=0;bool busy=false;
  Future<void> close(bool post)async{if(busy)return;final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(post?'ترحيل الجرد؟':'إلغاء الجرد؟'),content:Text(post?'ستتغير كميات المخزون حسب العد. يجب ألا تكون هناك حركة منذ بدء الجرد.':'لن تتغير الكميات.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('رجوع')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const RetailLabel('تأكيد', 'Confirm'))]));if(ok!=true||!mounted||busy)return;setState(()=>busy=true);try{if(post){await repo.post(widget.id);}else{await repo.cancel(widget.id);}if(mounted)Navigator.pop(context);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}finally{if(mounted)setState(()=>busy=false);}}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('جرد #${widget.id}'),actions:[if(widget.open)IconButton(tooltip:'إلغاء الجرد',onPressed:busy?null:()=>close(false),icon:const Icon(Icons.close))]),bottomNavigationBar:widget.open?SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:FilledButton(onPressed:busy?null:()=>close(true),child:const Text('ترحيل الجرد')))):null,body:FutureBuilder<List<Map<String,Object?>>>(key:ValueKey(rev),future:repo.lines(widget.id),builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();return ListView.builder(itemCount:s.data!.length,itemBuilder:(_,i){final row=s.data![i];return ListTile(title:Text('${row['name']}'),subtitle:Text('النظام: ${row['system_quantity']} • العد: ${row['counted']==1?row['counted_quantity']:'لم يعد'}'),trailing:Icon(row['counted']==1?Icons.check_circle_outline:Icons.edit_outlined),onTap:widget.open&&!busy?()async{if(await retailForm(context,'العد الفعلي',{'الكمية':row['counted']==1?'${row['counted_quantity']}':''},(v)=>repo.record(widget.id,row['id'] as int,int.parse(v['الكمية']!)))){if(mounted)setState(()=>rev++);}}:null);});}));
}
