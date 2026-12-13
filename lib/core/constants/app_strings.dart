import '../store/store_provider.dart';
class AppStrings {
  AppStrings._();

  // عام
  static String get appName => StoreProvider.current.name;
  static const String appTitle = 'نظام إدارة المتاجر';
  static const String yes = 'نعم';
  static const String no = 'لا';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String edit = 'تعديل';
  static const String delete = 'حذف';
  static const String add = 'إضافة';
  static const String search = 'بحث';
  static const String confirm = 'تأكيد';
  static const String loading = 'جاري التحميل...';
  static const String noData = 'لا توجد بيانات';
  static const String error = 'حدث خطأ';
  static const String success = 'تم بنجاح';
  static const String warning = 'تحذير';
  static const String required = 'حقل مطلوب';
  static const String back = 'رجوع';
  static const String next = 'التالي';
  static const String finish = 'إنهاء';

  // تسجيل الدخول
  static const String login = 'تسجيل الدخول';
  static const String logout = 'تسجيل الخروج';
  static const String username = 'اسم المستخدم';
  static const String password = 'كلمة المرور';
  static const String enterUsername = 'أدخل اسم المستخدم';
  static const String enterPassword = 'أدخل كلمة المرور';
  static const String loginSuccess = 'تم تسجيل الدخول بنجاح';
  static const String loginFailed = 'فشل تسجيل الدخول';
  static const String wrongCredentials = 'اسم المستخدم أو كلمة المرور غير صحيحة';
  static const String accountInactive = 'هذا الحساب معطل';
  static const String mustChangePassword = 'يجب تغيير كلمة المرور';
  static const String newPassword = 'كلمة المرور الجديدة';
  static const String confirmPassword = 'تأكيد كلمة المرور';
  static const String passwordMismatch = 'كلمتا المرور غير متطابقتين';
  static const String passwordChanged = 'تم تغيير كلمة المرور بنجاح';

  // الأدوار
  static const String manager = 'مدير المتجر';
  static const String worker = 'عامل / موظف';
  static const String selectRole = 'اختر نوع الدخول';
  static const String managerLogin = 'دخول المدير';
  static const String workerLogin = 'دخول العامل';

  // المنتجات
  static const String products = 'المنتجات';
  static const String product = 'منتج';
  static const String productName = 'اسم المنتج';
  static const String category = 'التصنيف';
  static const String model = 'الموديل';
  static const String sku = 'SKU';
  static const String barcode = 'الباركود';
  static const String quantity = 'الكمية';
  static const String purchasePrice = 'سعر الشراء';
  static const String salePrice = 'سعر البيع';
  static const String addProduct = 'إضافة منتج';
  static const String editProduct = 'تعديل منتج';
  static const String deleteProduct = 'حذف منتج';
  static const String lowStock = 'مخزون منخفض';
  static const String outOfStock = 'نفذ المخزون';

  // المبيعات
  static const String sales = 'المبيعات';
  static const String sale = 'بيع';
  static const String newSale = 'عملية بيع جديدة';
  static const String invoiceNumber = 'رقم الفاتورة';
  static const String totalAmount = 'المبلغ الإجمالي';
  static const String discount = 'الخصم';
  static const String netAmount = 'المبلغ الصافي';
  static const String paymentMethod = 'طريقة الدفع';
  static const String cash = 'نقداً';
  static const String wallet = 'محفظة';
  static const String walletName = 'اسم المحفظة';

  // المصروفات
  static const String expenses = 'المصروفات';
  static const String expense = 'مصروف';
  static const String addExpense = 'إضافة مصروف';
  static const String expenseDescription = 'التوضيح / سبب الصرف';
  static const String expenseAmount = 'المبلغ';
  static const String expenseDate = 'التاريخ';

  // الخزينة
  static const String cashbox = 'الخزينة';
  static const String cashboxBalance = 'رصيد الخزينة';
  static const String deposit = 'إيداع';
  static const String withdrawal = 'سحب';
  static const String transactionType = 'نوع الحركة';
  static const String transactionReason = 'سبب الحركة';

  // المحافظ
  static const String wallets = 'المحافظ الإلكترونية';
  static const String walletBalance = 'رصيد المحفظة';
  static const String addWallet = 'إضافة محفظة';
  static const String editWallet = 'تعديل محفظة';

  // التقارير
  static const String reports = 'التقارير';
  static const String dailyReport = 'تقرير يومي';
  static const String weeklyReport = 'تقرير أسبوعي';
  static const String monthlyReport = 'تقرير شهري';
  static const String yearlyReport = 'تقرير سنوي';
  static const String profit = 'الربح';
  static const String loss = 'الخسارة';

  // الحضور
  static const String attendance = 'الحضور والغياب';
  static const String checkIn = 'تسجيل دخول';
  static const String checkOut = 'تسجيل خروج';
  static const String workHours = 'ساعات العمل';

  // المستخدمون
  static const String users = 'المستخدمين';
  static const String addUser = 'إضافة مستخدم';
  static const String editUser = 'تعديل مستخدم';
  static const String fullName = 'الاسم الكامل';
  static const String phone = 'رقم الهاتف';
  static const String email = 'البريد الإلكتروني';
  static const String role = 'الدور';
  static const String active = 'نشط';
  static const String inactive = 'معطل';

  // الإعدادات
  static const String settings = 'الإعدادات';
  static const String storeSettings = 'إعدادات المتجر';
  static const String storeName = 'اسم المحل';
  static const String storeAddress = 'العنوان';
  static const String storePhone = 'رقم الهاتف';
  static const String currency = 'العملة';
  static const String language = 'اللغة';
  static const String darkMode = 'الوضع الليلي';
  static const String backup = 'النسخ الاحتياطي';
  static const String restore = 'استعادة البيانات';
  static const String sync = 'المزامنة';
  static const String syncNow = 'مزامنة الآن';

  // العملاء
  static const String customers = 'العملاء';
  static const String addCustomer = 'إضافة عميل';
  static const String customerName = 'اسم العميل';
  static const String customerPhone = 'رقم هاتف العميل';
  static const String customerDebt = 'ديون العميل';

  // الموردون
  static const String suppliers = 'الموردون';
  static const String addSupplier = 'إضافة مورد';
  static const String supplierName = 'اسم المورد';
  static const String supplierDebt = 'ديون المورد';

  // المشتريات
  static const String purchases = 'المشتريات';
  static const String addPurchase = 'تسجيل شراء';
  static const String purchaseDate = 'تاريخ الشراء';

  // الجرد
  static const String inventory = 'المخزون';
  static const String inventoryCount = 'الجرد';
  static const String startCount = 'بدء الجرد';
  static const String countedQuantity = 'الكمية الفعلية';
  static const String systemQuantity = 'الكمية بالنظام';
  static const String difference = 'الفرق';

  // النسخ الاحتياطي
  static const String createBackup = 'إنشاء نسخة احتياطية';
  static const String restoreBackup = 'استعادة نسخة';
  static const String backupSuccess = 'تم إنشاء النسخة بنجاح';
  static const String restoreSuccess = 'تمت الاستعادة بنجاح';

  // الإشعارات
  static const String notifications = 'الإشعارات';
  static const String markAllRead = 'تعليم الكل كمقروء';
  static const String noNotifications = 'لا توجد إشعارات';

  // سجل العمليات
  static const String auditLogs = 'سجل العمليات';
  static const String auditAction = 'الإجراء';
  static const String auditDate = 'التاريخ';
  static const String auditUser = 'المستخدم';

  // رسائل التأكيد
  static const String confirmDelete = 'هل أنت متأكد من الحذف؟';
  static const String confirmLogout = 'هل تريد تسجيل الخروج؟';
  static const String confirmSync = 'هل تريد المزامنة الآن؟';
  static const String confirmBackup = 'هل تريد إنشاء نسخة احتياطية؟';
}