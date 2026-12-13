import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/theme/retail_design.dart';
import '../../../modules/manager/data/repositories/wallet_repository.dart';
import '../data/credit_repository.dart';
import '../domain/retail_rules.dart';
import 'retail_screens.dart';
import '../data/retail_repository.dart';
import '../../../core/rbac/permission.dart';
import '../../../modules/manager/data/models/user_model.dart';
import '../../../modules/worker/presentation/screens/worker_pos_screen.dart';

class CustomerCreditScreen extends StatefulWidget {
  final int customerId;
  final String name;
  final UserModel? user;
  const CustomerCreditScreen({super.key,required this.customerId,required this.name,this.user});
  @override
  State<CustomerCreditScreen> createState()=>_CustomerCreditScreenState();
}
class _CustomerCreditScreenState extends State<CustomerCreditScreen>{
  final repo=CreditRepository();
  late Future<List<List<Map<String,Object?>>>> data=load();
  Future<List<List<Map<String,Object?>>>> load()=>Future.wait([repo.customers(),repo.debts(widget.customerId),repo.history(widget.customerId)]);
  void refresh()=>setState(()=>data=load());
  Future<bool> allowed(Permission permission) async => RetailRepository.allowed(await DatabaseHelper.instance.database, permission);
  Future<bool> canPurchase() async => await allowed(Permission.viewCustomers) && await allowed(Permission.createSale) && await allowed(Permission.createCreditSale);
  Future<void> purchase() async {
    final user=widget.user;
    if(user==null)return;
    await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>WorkerPosScreen(user:user,initialCustomerId:widget.customerId)));
    if(mounted)refresh();
  }
  String money(Object? minor)=>((minor as int? ?? 0)/100).toStringAsFixed(2);
  Future<void> limit(int value)async{
    final ok=await retailForm(context,'الحد الائتماني',{'الحد':money(value)},(v)=>repo.setLimit(widget.customerId,RetailRules.scaled(v['الحد']!,2)));
    if(ok&&mounted)refresh();
  }
  Future<void> collect(Map<String,Object?> debt)async{
    try{
      final wallets=await WalletRepository(DatabaseHelper.instance).getActiveWallets();
      if(!mounted)return;
      final options=<String,int?>{'نقداً':null,for(final w in wallets)'${w.id} | ${w.name}':w.id};
      final request=const Uuid().v4();
      final ok=await retailForm(context,'سند قبض — فاتورة #${debt['sale_id']}',{'المبلغ':money(debt['remaining_minor']),'وسيلة الدفع':'نقداً'},(v)async{
        final method=v['وسيلة الدفع']!;
        if(!options.containsKey(method))throw ArgumentError('وسيلة دفع غير صالحة');
        await repo.collect(debt['sale_id'] as int,request,RetailRules.scaled(v['المبلغ']!,2),walletId:options[method]);
      },choices:{'وسيلة الدفع':options.keys.toList()});
      if(ok&&mounted)refresh();
    }catch(error){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$error')));}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.name),actions:[IconButton(tooltip:'تحديث',onPressed:refresh,icon:const Icon(Icons.refresh))]),body:RetailWorkspace(child:FutureBuilder<List<List<Map<String,Object?>>>>(future:data,builder:(context,s){
    if(s.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text('${s.error}',textAlign:TextAlign.center),TextButton(onPressed:refresh,child:const Text('إعادة المحاولة'))]));
    if(!s.hasData)return const RetailStatus.loading();
    final lists=s.data!,debts=lists[1],entries=lists[2];
    final clients=lists[0].where((r)=>r['id']==widget.customerId).toList();
    final client=clients.isEmpty?null:clients.single;
    final today=DateTime.now().toIso8601String().substring(0,10);
    return ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('حساب العميل',style:Theme.of(context).textTheme.titleLarge),
        Text('إجمالي الدين المسجل (بما فيه القديم): ${client?['total_debt']??'—'}'),
        Text('حد الائتمان: ${money(client?['limit_minor'])}'),
        if(client!=null && widget.user?.isManager != false)OutlinedButton.icon(onPressed:()=>limit(client['limit_minor'] as int),icon:const Icon(Icons.tune),label:const Text('تعديل الحد الائتماني')),
        if(widget.user!=null)FutureBuilder<bool>(future:canPurchase(),builder:(context,p)=>p.data==true?FilledButton.icon(onPressed:purchase,icon:const Icon(Icons.add_shopping_cart),label:const RetailLabel('إضافة مشتريات آجلة','New credit purchase')):const SizedBox.shrink()),
        const Text('تسويات هذه الشاشة تخص فواتير الائتمان الجديدة فقط. لا تعدل الأرصدة التاريخية غير المطابقة.'),
      ]))),
      const SizedBox(height:16),Text('الفواتير والاستحقاقات',style:Theme.of(context).textTheme.titleLarge),
      if(debts.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('لا توجد فواتير آجلة جديدة')),
      for(final d in debts)Card(child:ListTile(leading:Icon((d['remaining_minor'] as int)>0?Icons.pending_actions:Icons.check_circle_outline),title:Text('فاتورة #${d['sale_id']} • ${money(d['remaining_minor'])} ${d['currency']}'),subtitle:Text('الاستحقاق: ${d['due_date']} • المقبوض لاحقاً: ${money(d['collected_minor'])}${(d['remaining_minor'] as int)>0&&(d['due_date'] as String).compareTo(today)<0?' • متأخرة':''}'),trailing:(d['remaining_minor'] as int)>0?FutureBuilder<bool>(future:allowed(Permission.collectCustomerDebt),builder:(context,p)=>p.data==true?TextButton(onPressed:()=>collect(d),child:const RetailLabel('قبض','Collect')):const SizedBox.shrink()):null)),
      const SizedBox(height:16),Text('كشف الحركات المحاسبية المرحلة',style:Theme.of(context).textTheme.titleLarge),
      if(entries.isEmpty)const Text('لا توجد حركات'),
      for(final e in entries)ListTile(title:Text('${e['direction']=='debit'?'مدين':'دائن'} ${money(e['amount_minor'])} ${e['currency']}'),subtitle:Text('${e['business_date']} • ${e['source_type']} #${e['source_id']}')),
    ]);
  })));
}
