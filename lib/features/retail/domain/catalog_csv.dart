import '../../../modules/manager/data/models/product_model.dart';
import 'retail_rules.dart';

class CatalogDraft {
  final int row;
  final ProductModel product;
  final Map<int,String> fields;
  const CatalogDraft(this.row,this.product,this.fields);
}

/// UTF-8 comma-separated records with RFC-style doubled quotes. No executable cells.
class CatalogCsv {
  static const columns = ['name','sku','barcode','category_id','purchase_price','sale_price','min_quantity','description'];
  static const maxRows = 1000;
  static const maxBytes = 2 * 1024 * 1024;
  static List<List<String>> decode(String input) {
    if(input.startsWith('\uFEFF')) input=input.substring(1);
    final rows=<List<String>>[];
    var row=<String>[];
    var cell=StringBuffer();
    var quoted=false, closed=false;
    void finishCell(){row.add(cell.toString());cell=StringBuffer();closed=false;}
    void finishRow(){finishCell();if(row.any((v)=>v.isNotEmpty)){rows.add(row);}row=<String>[];if(rows.length>maxRows+1)throw const FormatException('الحد 1000 سجل');}
    for(var i=0;i<input.length;i++){
      final c=input[i];
      if(quoted){
        if(c=='"'){
          if(i+1<input.length&&input[i+1]=='"'){cell.write('"');i++;}else{quoted=false;closed=true;}
        }else{cell.write(c);}
      }else if(c==','){finishCell();}
      else if(c=='\n'||c=='\r'){if(c=='\r'&&i+1<input.length&&input[i+1]=='\n'){i++;}finishRow();}
      else if(c=='"'&&!closed&&cell.isEmpty){quoted=true;}
      else {if(closed||c=='"')throw const FormatException('صيغة اقتباس CSV غير صالحة');cell.write(c);}
    }
    if(quoted)throw const FormatException('اقتباس غير مغلق');
    if(row.isNotEmpty||cell.isNotEmpty||closed){finishRow();}
    return rows;
  }
  static String encode(Iterable<Iterable<Object?>> rows) {
    String safe(Object? value){
      var s=value?.toString()??'';
      // Prevent spreadsheet formula execution on opening an exported CSV.
      if(RegExp(r'^[\s]*[=+@-]').hasMatch(s)){s="'$s";}
      return '"${s.replaceAll('"','""')}"';
    }
    return '\uFEFF${rows.map((row)=>row.map(safe).join(',')).join('\r\n')}\r\n';
  }
  static List<CatalogDraft> parse(String input) {
    final rows=decode(input);
    if(rows.length<2)throw const FormatException('أضف سجلًا واحدًا على الأقل بعد العناوين');
    final header=rows.first.map((v)=>v.trim()).toList();
    if(header.toSet().length!=header.length||!columns.every(header.contains)||header.any((v)=>!columns.contains(v)&&!RegExp(r'^field_[1-9][0-9]*$').hasMatch(v)))throw const FormatException('عناوين غير صالحة؛ استخدم القالب أو أعد ترتيب أعمدته');
    final result=<CatalogDraft>[];
    final errors=<String>[];
    for(var i=1;i<rows.length;i++){
      try{
        final values=rows[i];
        if(values.length!=header.length)throw const FormatException('عدد الأعمدة غير مطابق');
        final m=Map<String,String>.fromIterables(header,values);
        String get(String key)=>m[key]!.trim();
        String? optional(String key)=>get(key).isEmpty?null:get(key);
        final name=get('name'), sku=get('sku'), barcode=get('barcode');
        if(name.isEmpty||name.length>200||sku.length>128||barcode.length>128||get('description').length>2000)throw const FormatException('اسم أو وصف أو رمز غير صالح');
        final category=optional('category_id');
        final categoryId=category==null?null:int.tryParse(category);
        if(category!=null&&(categoryId==null||categoryId<=0))throw const FormatException('معرّف التصنيف غير صالح');
        final minimum=int.tryParse(get('min_quantity'));
        if(minimum==null||minimum<0||minimum>2147483647)throw const FormatException('حد الطلب غير صالح');
        final purchase=RetailRules.scaled(get('purchase_price'),2)/100;
        final sale=RetailRules.scaled(get('sale_price'),2)/100;
        result.add(CatalogDraft(i+1,ProductModel(uuid:'',name:name,sku:optional('sku'),barcode:optional('barcode'),categoryId:categoryId,purchasePrice:purchase,salePrice:sale,minQuantityAlert:minimum,description:optional('description')),{for(final k in header.where((k)=>k.startsWith('field_')))if(m[k]!.trim().isNotEmpty)int.parse(k.substring(6)):m[k]!}));
      }catch(e){errors.add('السجل ${i+1}: $e');}
    }
    if(errors.isNotEmpty)throw FormatException(errors.join('\n'));
    return result;
  }
}
