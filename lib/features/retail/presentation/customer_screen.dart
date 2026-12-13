import '../../../core/theme/retail_design.dart';
import 'customer_credit_screen.dart';
import '../../../modules/manager/data/models/user_model.dart';
import 'package:flutter/material.dart';
import '../../../core/database/database_helper.dart';
import '../../../modules/manager/data/models/customer_model.dart';
import '../../../modules/manager/data/repositories/customer_repository.dart';
import 'retail_screens.dart';

class RetailCustomersScreen extends StatefulWidget {
  final UserModel? user;
  const RetailCustomersScreen({super.key, this.user});
  @override State<RetailCustomersScreen> createState()=>_RetailCustomersState();
}
class _RetailCustomersState extends State<RetailCustomersScreen>{
  final repo=CustomerRepository(DatabaseHelper.instance);
  int rev=0;String search='';
  Future<void> edit([CustomerModel? c])async{
    if(await retailForm(context,'${c==null?'إضافة':'تعديل'} عميل',{'الاسم':c?.fullName??'','الهاتف':c?.phone??'','العنوان':c?.address??'','ملاحظات':c?.notes??''},(v)async{
      final name=v['الاسم']!.trim();if(name.isEmpty)throw ArgumentError('اسم العميل مطلوب');
      final data=CustomerModel(id:c?.id,uuid:c?.uuid??'',fullName:name,phone:v['الهاتف']!.trim().isEmpty?null:v['الهاتف']!.trim(),address:v['العنوان'],notes:v['ملاحظات'],email:c?.email,totalPurchases:c?.totalPurchases??0,totalDebt:c?.totalDebt??0,isActive:c?.isActive??true,branchId:c?.branchId,createdAt:c?.createdAt);
      if(c==null){await repo.addCustomer(data);}else{await repo.updateCustomer(data);}
    })&&mounted){setState(()=>rev++);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const RetailLabel('العملاء', 'Customers')),floatingActionButton:widget.user?.isManager == false ? null : FloatingActionButton(onPressed:()=>edit(),child:const Icon(Icons.person_add)),body:Column(children:[Padding(padding:const EdgeInsets.all(12),child:TextField(onChanged:(v)=>setState(()=>search=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'بحث بالاسم أو الهاتف'))),Expanded(child:FutureBuilder<List<CustomerModel>>(key:ValueKey('$rev/$search'),future:search.isEmpty?repo.getAllCustomers():repo.searchCustomers(search),builder:(context,s){if(s.hasError)return RetailStatus.error(message: '${s.error}');if(!s.hasData)return const RetailStatus.loading();if(s.data!.isEmpty)return const RetailStatus.empty(message: 'لا يوجد عملاء');return ListView.builder(itemCount:s.data!.length,itemBuilder:(_,i){final c=s.data![i];return ListTile(title:Text(c.fullName),subtitle:Text('${c.phone??'—'} • الدين المسجل: ${c.totalDebt}'),trailing:widget.user?.isManager == false ? null : IconButton(tooltip:'تعديل العميل',icon:const Icon(Icons.edit_outlined),onPressed:()=>edit(c)),onTap:()async{await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>CustomerCreditScreen(customerId:c.id!,name:c.fullName,user:widget.user)));if(mounted)setState(()=>rev++);});});}))]));
}
