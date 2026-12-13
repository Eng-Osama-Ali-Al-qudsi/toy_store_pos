import '../../../core/theme/retail_design.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/database/database_helper.dart';
import '../../../modules/manager/data/repositories/product_repository.dart';
import '../domain/catalog_csv.dart';

class CatalogTransferScreen extends StatefulWidget {
  const CatalogTransferScreen({super.key});
  @override
  State<CatalogTransferScreen> createState()=>_CatalogTransferScreenState();
}
class _CatalogTransferScreenState extends State<CatalogTransferScreen> {
  final repo=ProductRepository(DatabaseHelper.instance);
  List<CatalogDraft> drafts=[];
  List<String> errors=[];
  String? message;
  bool busy=false;
  Future<void> run(Future<void> Function() task) async {
    if(busy)return;
    setState((){busy=true;message=null;});
    try{await task();}catch(e){if(mounted)setState(()=>message='$e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> pick() async {
    setState((){drafts=[];errors=[];});
    final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['csv'],withData:false);
    if(picked==null||!mounted)return;
    final item=picked.files.single;
    if(item.path==null||item.size>CatalogCsv.maxBytes)throw StateError('ملف غير صالح أو أكبر من 2 MB');
    final file=File(item.path!);
    if(await file.length()>CatalogCsv.maxBytes)throw StateError('الملف كبير');
    final List<CatalogDraft> parsed;
    try{parsed=CatalogCsv.parse(await file.readAsString());}
    on FormatException catch(e){if(mounted)setState(()=>errors=e.message.split('\n'));return;}
    final issues=await repo.previewCatalog(parsed);
    if(mounted)setState((){drafts=parsed;errors=issues;});
  }
  Future<void> reference() async {
    final values=await repo.catalogColumnReference();
    if(!mounted)return;
    await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:const RetailLabel('مرجع أعمدة الاستيراد', 'Import column reference'),content:SizedBox(width:400,child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('استخدم المعرفات التالية. * يعني مطلوب عند انطباق الحقل.'),for(final value in values)Padding(padding:const EdgeInsets.symmetric(vertical:4),child:SelectableText(value))]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const RetailLabel('إغلاق', 'Close'))]));
  }
  Future<void> export(bool template) async {
    final csv=await repo.catalogCsv(template:template);
    final data=Uint8List.fromList(utf8.encode(csv));
    if(data.length>CatalogCsv.maxBytes)throw StateError('الملف الناتج أكبر من الحد المدعوم');
    final path=await FilePicker.platform.saveFile(dialogTitle:'حفظ CSV',fileName:template?'catalog_template.csv':'catalog.csv',bytes:data);
    if(path!=null&&mounted)setState(()=>message='تم حفظ الملف');
  }
  Future<void> commit() async {
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const RetailLabel('تأكيد الاستيراد', 'Confirm import'),content:Text('إنشاء ${drafts.length} منتجًا جديدًا بكميات صفرية؟ لن تعدّل المنتجات الحالية.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const RetailLabel('إلغاء', 'Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const RetailLabel('استيراد', 'Import'))]));
    if(ok!=true||!mounted)return;
    final count=await repo.importCatalog(drafts);
    if(mounted)setState((){drafts=[];errors=[];message='تم إنشاء $count منتجًا';});
  }
  @override Widget build(BuildContext context)=>PopScope(canPop:!busy,child:Scaffold(appBar:AppBar(title:const RetailLabel('استيراد وتصدير المنتجات', 'Import and export products')),body:SafeArea(child:Column(children:[
    Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('CSV UTF-8: حتى 1000 منتج و2 MB. ابدأ بالقالب. التصنيف والحقول حسب معرفاتها في المتجر. المخزون صفر؛ لا يعدّل السجلات القديمة. الصور والدفعات والوحدات تضبط من بطاقة المنتج.'),
      const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[OutlinedButton.icon(onPressed:busy?null:()=>run(()=>export(true)),icon:const Icon(Icons.download_outlined),label:const RetailLabel('القالب', 'Template')),TextButton(onPressed:busy?null:()=>run(reference),child:const Text('مرجع الأعمدة')),OutlinedButton.icon(onPressed:busy?null:()=>run(()=>export(false)),icon:const Icon(Icons.file_download_outlined),label:const RetailLabel('تصدير الدليل', 'Export catalog')),FilledButton.icon(onPressed:busy?null:()=>run(pick),icon:const Icon(Icons.upload_file),label:const RetailLabel('معاينة ملف', 'Preview file'))]),
      if(busy)const LinearProgressIndicator(),
      if(message!=null)SelectableText(message!,maxLines:5),
    ])),
    Expanded(child:errors.isNotEmpty?ListView.builder(itemCount:errors.length,itemBuilder:(_,i)=>ListTile(leading:const Icon(Icons.error_outline),title:Text(errors[i]))):drafts.isEmpty?const RetailStatus.empty(message: 'اختر ملفًا للمعاينة'):ListView.builder(itemCount:drafts.length,itemBuilder:(_,i){final p=drafts[i].product;return ListTile(title:Text(p.name),subtitle:Text('${p.sku??'—'} • ${p.barcode??'—'}'),trailing:Text('${p.salePrice}'));})),
    Padding(padding:const EdgeInsets.all(12),child:FilledButton(onPressed:busy||drafts.isEmpty||errors.isNotEmpty?null:()=>run(commit),child:Text('استيراد ${drafts.length} منتج'))),
  ]))));
}
