class BusinessPreset {
  final String id;
  final String label;
  final List<String> categories;
  const BusinessPreset(this.id, this.label, this.categories);

  static const all = <BusinessPreset>[
    BusinessPreset('general', 'متجر عام', ['عام']),
    BusinessPreset('grocery', 'بقالة ومواد غذائية', ['مواد غذائية', 'مشروبات', 'منظفات']),
    BusinessPreset('shoes', 'أحذية', ['أحذية رجالية', 'أحذية نسائية', 'أحذية أطفال']),
    BusinessPreset('toys', 'ألعاب', ['ألعاب أطفال', 'دمى', 'سيارات', 'ألعاب تعليمية', 'دراجات']),
    BusinessPreset('bags', 'حقائب', ['حقائب يد', 'حقائب سفر', 'حقائب ظهر']),
    BusinessPreset('clothing', 'ملابس', ['رجالي', 'نسائي', 'أطفال']),
    BusinessPreset('perfume', 'عطور', ['عطور', 'بخور']),
    BusinessPreset('electronics', 'إلكترونيات', ['أجهزة', 'ملحقات']),
    BusinessPreset('home', 'أدوات منزلية', ['مطبخ', 'منزل']),
    BusinessPreset('custom', 'نشاط مخصص', ['عام']),
  ];
  static BusinessPreset byId(String id) => all.firstWhere((p) => p.id == id, orElse: () => all.first);
}
