import 'package:flutter/material.dart';
import '../../../../core/theme/retail_design.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/models/user_model.dart';
import '../../data/models/attendance_model.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/user_repository.dart';

class AttendanceScreen extends StatefulWidget {
  final UserModel user;
  const AttendanceScreen({super.key, required this.user});
  @override State<AttendanceScreen> createState()=>_AttendanceScreenState();
}
class _AttendanceScreenState extends State<AttendanceScreen>{
  final repo=AttendanceRepository(DatabaseHelper.instance);
  List<AttendanceModel> records=[];
  Map<int,String> names={};
  bool busy=true,automatic=false;
  int days=1;
  String query='', error='';
  String tr(String ar,String en)=>RetailDesign.tr(context,ar,en);
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    if(!mounted)return;setState(()=>busy=true);
    try{
      final rows=await repo.getAllAttendance();
      final users=await UserRepository(DatabaseHelper.instance).getAllUsers();
      final policy=await repo.automaticPolicy();
      if(mounted)setState((){records=rows;names={for(final u in users)u.id!:u.fullName};automatic=policy;error='';});
    }catch(e){if(mounted)setState(()=>error='$e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> policy(bool value)async{
    setState(()=>busy=true);try{await repo.setAutomatic(value);await load();}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> resolve(AttendanceModel row)async{
    final now=DateTime.now();
    if(row.checkInTime.isAfter(now))return;
    final selected=await showDatePicker(context:context,firstDate:DateTime(row.checkInTime.year,row.checkInTime.month,row.checkInTime.day),lastDate:now,initialDate:DateTime(row.checkInTime.year,row.checkInTime.month,row.checkInTime.day));
    if(selected==null||!mounted)return;
    final time=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(row.checkInTime));
    if(time==null||!mounted)return;
    final end=DateTime(selected.year,selected.month,selected.day,time.hour,time.minute);
    String reason='';
    final confirm=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(scrollable:true,title:Text(tr('مراجعة وقت الانصراف','Confirm actual clock-out')),content:Column(mainAxisSize:MainAxisSize.min,children:[Text('$end'),TextField(onChanged:(v)=>reason=v,decoration:InputDecoration(labelText:tr('سبب المراجعة','Reason')))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(tr('إلغاء','Cancel'))),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(tr('تأكيد','Confirm')))]));
    if(confirm!=true||!mounted)return;
    try{await repo.resolveOpen(row.id!,end,reason);await load();}catch(e){if(mounted)setState(()=>error='$e');}
  }
  @override Widget build(BuildContext context){
    final now=DateTime.now(),start=DateTime(now.year,now.month,now.day-days+1);
    final rows=records.where((r)=>(r.checkOutTime==null||!r.checkInTime.isBefore(start))&&('${names[r.userId]??r.userId}'.toLowerCase().contains(query.toLowerCase()))).toList();
    return Scaffold(appBar:AppBar(title:Text(tr('جلسات الموظفين','Staff work sessions')),actions:[IconButton(onPressed:busy?null:load,icon:const Icon(Icons.refresh),tooltip:tr('تحديث','Refresh'))]),body:RetailList(children:[
      SwitchListTile(title:Text(tr('ربط الحضور بالدخول والخروج الصريح','Clock in/out on explicit sign-in/out')),subtitle:Text(tr('الإغلاق أو انتهاء جلسة الأمان لا يحتسب انصرافاً. الجلسات المفتوحة تحتاج مراجعة عند الشك.','App closure or session expiry does not clock out. Review unresolved sessions.')),value:automatic,onChanged:busy?null:policy),
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:tr('بحث بالاسم','Search employee'))),
      Wrap(spacing:8,children:[for(final d in [1,7,30,365])ChoiceChip(label:Text('$d ${tr('يوم','days')}'),selected:days==d,onSelected:(v){if(v)setState(()=>days=d);})]),
      RetailMetricBanner(label:tr('الساعات المكتملة حسب بداية الجلسة','Closed hours by session start date'),value:rows.fold<double>(0,(n,r)=>n+(r.workHours??0)).toStringAsFixed(2),icon:Icons.schedule),
      if(busy)const LinearProgressIndicator(),if(error.isNotEmpty)Text(error,style:TextStyle(color:Theme.of(context).colorScheme.error)),
      if(rows.isEmpty&&!busy)Text(tr('لا توجد جلسات','No sessions')),
      for(final row in rows)Card(child:ListTile(leading:Icon(row.checkOutTime==null?Icons.pending_actions:Icons.check_circle_outline),title:Text(names[row.userId]??'#${row.userId}'),subtitle:Text('${row.checkInTime.toString().substring(0,16)} — ${row.checkOutTime?.toString().substring(0,16)??tr('مفتوحة','Open')}'),trailing:row.checkOutTime==null?TextButton(onPressed:busy?null:()=>resolve(row),child:Text(tr('مراجعة','Review'))):Text('${row.workHours?.toStringAsFixed(2)??'—'} ${tr('ساعة','h')}'))),
    ]));
  }
}
