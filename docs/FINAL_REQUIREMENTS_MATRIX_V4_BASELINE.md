# V4 — مصفوفة الإغلاق (V1/V2/V3/V4)

الحالات الرسمية: NOT_IMPLEMENTED / PARTIALLY_IMPLEMENTED / IMPLEMENTED_UNVERIFIED / TESTED_PASS / TESTED_FAIL. TESTED_PASS هنا محصور بالاختبار المحدد على SQLite أو فحص الأرشيف، ولا يساوي قبول دورة تطبيق. جميع اختبارات Dart/Flutter والجهاز غير مشغلة. راجع مصفوفة V1–V3 التاريخية في REQUIREMENTS_CLOSURE_MATRIX.md.

| رقم V4 / الأوامر السابقة | الوظيفة | الحالة | الشاشة / الملف | الخدمة / الجداول | اختبار القبول ونتيجته | القيود |
|---|---|---|---|---|---|---|
| 01–02 | حفظ المصدر ومعرفات التطبيق | TESTED_PASS | archive, app_constants.dart | DatabaseHelper / toy_store.db | مقارنة المسارات وSHA، ZIP CRC | تكافؤ السلوك غير مثبت |
| 01–02 | معمارية موحدة وإصلاح البناء | PARTIALLY_IMPLEMENTED | lib/features/retail وmodules | المستودعات | source wiring pass | لا Flutter SDK ولا سجل أخطاء جهاز؛ لم يُعد هندسة كل الملفات |
| 03.1–5 | دقة نقدية وترحيل REAL وفروق التقريب | PARTIALLY_IMPLEMENTED | ReconciliationScreen, JournalScreen | RetailRules, retail_money_*, retail_journals | SQL V8 migration pass | REAL باقٍ، لا أرصدة افتتاحية أو فروق تقريب معتمدة؛ scale=2 |
| 03.6–10 | دليل حسابات ثابت بالرموز وقيود يومية مزدوجة جديدة | IMPLEMENTED_UNVERIFIED | JournalScreen / journal_repository.dart | JournalRepository / journals,pairs | actual movement SQL + unique + amount constraints PASS؛ Dart FFI pending | لا دليل حسابات قابل للتعديل، لا ترحيل تاريخي أو قائمة كاملة؛ ليس دفتر أستاذ معتمد |
| 03.11–12 | سندات قبض وصرف | PARTIALLY_IMPLEMENTED | Cashbox, wallet screens | cashbox/wallet repositories, journals | source wiring PASS | حركات يدوية إلى حساب معلّق؛ لا نموذج سند مصنف مستقل |
| 03.13 | بيع نقدي/محفظة | IMPLEMENTED_UNVERIFIED | WorkerPosScreen | SaleRepository / sales,payments,journals,products | source + SQL PASS؛ FFI pending | دورة جهاز غير مختبرة |
| 03.14 | شراء نقدي/آجل | IMPLEMENTED_UNVERIFIED | PurchaseForm/Detail | PurchaseRepository / purchases,supplier_debts,journals | source + SQL migration PASS | لا سياسة تكلفة موحدة للمنتجات غير المتتبعة |
| 03.15–18 | ذمم العملاء، دفعات جزئية ومختلطة | NOT_IMPLEMENTED | CustomerScreen دليل فقط | customers | غير مشغل | لا بيع آجل أو ذمة عميل متكاملة؛ سداد المورد الجزئي موجود V2 |
| 03.19–21 | ضرائب ثابتة/نسبية شاملة/غير شاملة وخصومات | NOT_IMPLEMENTED | POS | tax_configs القديم ليس تطبيقًا | غير منفذ | المبيعات الحالية ترفض الضريبة والخصم |
| 03.22 | مرتجع بيع كلي/جزئي | PARTIALLY_IMPLEMENTED | RefundScreen | RefundRepository / returns, retail_refund_lines, batch_returns, journals | SQL constraints, profit query PASS؛ Dart pending | فاتورة غير مخصومة ومدفوعة نقد/محفظة فقط؛ استرجاع الدفعة الأصلية |
| 03.23 | مرتجع شراء | NOT_IMPLEMENTED | — | — | غير منفذ | لا مسار تجاري كامل |
| 03.24–27 | المصروفات والإيرادات والتحويلات والخزنة والمحافظ | PARTIALLY_IMPLEMENTED | Expense, Cashbox, Wallet | repositories / legacy + journals | source wiring PASS | لا تحويل ذري جديد شامل؛ الحساب المعلق ليس إيرادًا؛ REAL باقٍ |
| 03.28–34 | ورديات وعملات وصرف تاريخي وكشف حساب وقوائم مالية | PARTIALLY_IMPLEMENTED | BusinessDay, JournalScreen, reports | journals, business_days, legacy | actual journal summary SQL PASS | لا إقفال محاسبي، لا FX، لا ميزان مراجعة كامل أو قائمة دخل معتمدة |
| 04.1–10 | دفعات/تشغيلة/إنتاج/صلاحية/FEFO وتكلفة | IMPLEMENTED_UNVERIFIED | BatchScreen, PurchaseForm, WorkerPos, RefundScreen | BatchRepository / batch_products,purchase_batch_info,batches,batch_sales,batch_returns | actual FEFO filter, quantity constraints, SQL profit PASS؛ FFI service pending | تفعيل قبل أول شراء أو بيع فقط؛ لا اختيار يدوي للدفعة؛ منع المنتهي دائمًا عند التفعيل |
| 04.11–12 | تسلسل وضمان | NOT_IMPLEMENTED | — | — | غير منفذ | لا تتبع serial |
| 04.13–16 | تالف/مفقود/منتهي وجرد | PARTIALLY_IMPLEMENTED | BatchScreen, InventoryCountScreen | discard/InventoryCountRepository / inventory_movements,journals | constraints PASS؛ Dart pending | إتلاف الدفعات يقيد التكلفة؛ فروق الجرد للدفعات ترفض حتى تسوية الدفعة؛ الجرد غير المتتبع بلا قيد مالي كامل |
| 04.17–22 | انخفاض/تنبيهات/راكد/حركات | PARTIALLY_IMPLEMENTED | ExpiringBatchesScreen, reconciliation, product screens | expiring, movements / batches,products | SQL expiry + sellable PASS | تنبيه شاشة 30 يومًا وليس إشعار خلفية؛ الراكد محدود |
| 04.23 | تحويل الوحدات ووزن | PARTIALLY_IMPLEMENTED | POS / شراء | RetailRules.baseQuantity / units | reference host PASS | أصغر وحدة صحيحة؛ لا snapshot شامل للوحدة المختارة |
| 05.1–11 | توليد متغيرات متعددة وأرصدة مستقلة | IMPLEMENTED_UNVERIFIED | RetailProductScreen | generateVariants/_insertVariant / products,retail_variants,units,fields | Dart test 12 combinations pending؛ SQL unique PASS موروث | حد 100 في العملية، SKU تلقائي، باركود يدوي، الخصائص المطابقة محفوظة؛ لا مولد باركود أو تحرير أسعار جماعي |
| 05.12 | تحرير مخزون وأسعار جماعي | NOT_IMPLEMENTED | — | — | غير منفذ | تعديل فردي موجود |
| 05.13 | حقول ديناميكية بحث وتقارير واستيراد وتصدير | PARTIALLY_IMPLEMENTED | RetailCenter, POS, product | RetailRepository / retail_fields,values,history | V7 source/SQL PASS | لا استيراد/تصدير شامل ولا فلاتر متخصصة كاملة |
| 06.1–6 | POS بحث، باركود نصي، متغير، وحدة، وزن، صلاحية | PARTIALLY_IMPLEMENTED | WorkerPosScreen | ProductRepository, BatchRepository | actual sellable SQL PASS؛ Flutter pending | لا مسح كاميرا جديد؛ FEFO تلقائي؛ لا serial |
| 06.7–12 | خصومات/ضرائب/عميل/طرق دفع متعددة وآجل | NOT_IMPLEMENTED | — | — | غير منفذ | يتطلب دورة مرتجع وتحصيل ومطابقة كاملة |
| 06.13–17 | تعليق، إتمام، طباعة، مرتجع، كشف عميل، تكرار | PARTIALLY_IMPLEMENTED | POS, sales | HeldCart, Sale, Refund repositories | SQL rollback + UUID source wiring PASS | UUID ثابت في الجلسة والسلة؛ ليس idempotency عام لكل العمليات؛ الطباعة والجهاز غير مختبرين؛ لا كشف ذمة عميل |
| 07–08 | نظام تصميم وتخصيص مركزي ومعاينة | PARTIALLY_IMPLEMENTED | StoreIdentityScreen, app.dart, role_selection | StoreProfile/Provider / store_settings | Dart profile roundtrip pending | وصف، زوايا البطاقات والأزرار، ألوان وشعار؛ شاشات ذات style صريح لا ترث كل السمات؛ لا تغيير خطوط وأيقونات/خلفيات/كل الاختصارات ولا إعادة تصميم كاملة |
| 09 | معالج إعداد 10 مراحل | PARTIALLY_IMPLEMENTED | FirstRunWizardScreen | Auth/StoreProvider | Dart pending | معالج V3 موروث، لم ينفذ 10 مراحل، لا عملة ديناميكية |
| 10 | لوحة تحكم ديناميكية وتقارير | PARTIALLY_IMPLEMENTED | dashboard/home/report, journal, expiry | ReportRepository | actual profit SQL PASS | لا تخصيص مؤشرات/ديون عميل/كل الفترات/أداء موحد؛ لوحة التحكم القديمة تحتاج اختبارًا |
| 11 | مراجعة الأقسام الثلاثين | PARTIALLY_IMPLEMENTED | UI_SCREEN_INVENTORY, FEATURE_PARITY_MATRIX | متعدد | static inventory PASS؛ UI غير مشغل | لا مراجعة تنفيذية لكل زر/شاشة |
| 12 | RBAC، الجلسات، تجزئة، تدقيق | PARTIALLY_IMPLEMENTED | RetailPermissions, invoice, wallet | RetailRepository.require, SessionManager | source checks PASS؛ Flutter pending | حراسة عمليات جديدة وقراءات فواتير؛ ليست RBAC لكل الخدمات، لا تشفير SQLite |
| 13 | نسخ V8 مشفرة واستعادة وترحيل | IMPLEMENTED_UNVERIFIED | RetailBackupScreen | RetailBackupRepository, BackupCipher | SQL roundtrip PASS؛ Dart cipher pending | لا Android، لا صور غير مدارة، النسخة الفيزيائية قبل الترقية غير مشفرة |
| 14 | قبول الأنشطة السبعة | PARTIALLY_IMPLEMENTED | BUSINESS_SCENARIOS_TESTS | خدمات متعددة | host SQL جزئي؛ دورات Flutter غير مشغلة | إلكترونيات serial غير منفذ، ذمم وضرائب غير مكتملة |
| 15 | قبول مالي رقمي | PARTIALLY_IMPLEMENTED | FINANCIAL_ACCEPTANCE_TESTS | journal/batch/sale | actual SQL PASS محدد؛ FFI pending | لا اختبار مالي شامل أو فتح أرصدة |
| 16 | Flutter analyze/test وAPK | NOT_IMPLEMENTED | VERIFY_AND_BUILD.ps1 | Flutter toolchain | لم ينفذ | SDK/Dart/Android SDK غير متاحة، لا APK |
| 17–18 | التقارير والحزمة | TESTED_PASS | manifest, docs, ZIP | archive | CRC وملفات المصدر | الحزمة مصدرية لا إنتاجية |
