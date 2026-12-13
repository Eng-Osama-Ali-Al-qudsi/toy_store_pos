/// Parses administrator-defined axes: Size=40,41;Color=Black,White.
/// Canonical ordering ensures repeated combinations are not duplicated.
class VariantMatrix {
  static List<String> generate(String definition) {
    final axes=<String,List<String>>{};
    for(final part in definition.split(';')) {
      final pair=part.split('=');
      if(pair.length!=2)throw const FormatException('اكتب الخاصية=قيمة,قيمة؛ باستخدام ; للفصل');
      final name=pair[0].trim();
      final values=pair[1].split(',').map((v)=>v.trim()).toSet().toList()..sort();
      if(name.isEmpty||name.length>40||axes.containsKey(name)||values.any((v)=>v.isEmpty||v.length>40||v.contains(' | ')))throw const FormatException('تعريف خاصية غير صالح');
      if(name.contains(' | '))throw const FormatException('اسم خاصية غير صالح');
      axes[name]=values;
    }
    if(axes.isEmpty||axes.length>6)throw const FormatException('من خاصية واحدة إلى ست خصائص');
    var combinations=<String>[''];
    final names=axes.keys.toList()..sort();
    for(final name in names){
      final values=axes[name]!;
      if(combinations.length*values.length>100)throw const FormatException('الحد الأقصى 100 تركيبة في العملية');
      combinations=[for(final row in combinations)for(final value in values) '${row.isEmpty?'':'$row | '}$name=$value'];
    }
    if(combinations.any((v)=>v.length>150))throw const FormatException('اسم التركيبة طويل جدًا');
    return combinations;
  }
}
