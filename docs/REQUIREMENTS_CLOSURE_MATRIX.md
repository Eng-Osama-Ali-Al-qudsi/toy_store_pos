# V9 current status — source release candidate; NOT production approved
| ID | Requirement | Screen/source/service | Permission | Data | Test/evidence | Status | Remaining |
|---|---|---|---|---|---|---|---|
| V9-01 | screen improvements | inventory and screen-by-screen report; existing services | existing | existing | source diff only | PARTIALLY_IMPLEMENTED | full redesign all screens |
| V9-02 | adaptive contrast and font | StoreIdentityScreen, StoreProfile, app.dart | manager save | store_settings | v9_presentation_test not run | IMPLEMENTED_UNVERIFIED | legacy fixed styling and device |
| V9-03 | dashboard/menu preview | DisplayPreferencesScreen, StoreProvider | manager | store_settings | inherited widget not rerun | IMPLEMENTED_UNVERIFIED | safe optional scope remains two sections |
| V9-04 | onboarding appearance checkpoint | FirstRunWizardScreen, SetupDraft | first run | secure storage | new test not run | IMPLEMENTED_UNVERIFIED | complete wizard partial |
| V9-05 | receipt terms and template | StoreIdentityScreen, StoreProvider, ReceiptPresentation | manager | store_settings, sales | new integration not run | IMPLEMENTED_UNVERIFIED | full designer partial |
| V9-06 | PDF output | receipt preview, existing sales/POS | invoice read & ownership | sale snapshots | source only | IMPLEMENTED_UNVERIFIED | plugin, print, A4, vouchers |
| V9-07 | V11 DDL preservation | DatabaseHelper, receiptSchemaV11 | migration | sales | actual SQLite fixture preservation | TESTED_PASS | Android migration pending |
| V9-08 | V11 encrypted backup | RetailBackupRepository | manager gate inherited | schema/managed PNG | source and new integration unrun | IMPLEMENTED_UNVERIFIED | actual restore |
| V9-09 | complete bilingual/accessibility | RetailDesign, RetailLabel | n/a | locale settings | widget test unrun | PARTIALLY_IMPLEMENTED | complete coverage |
| V9-10 | historical accounting, opening/FX | inherited journal | existing | V10 financial tables | unchanged, no new runtime | PARTIALLY_IMPLEMENTED | complete accounting and FX |
| V9-11 | serial/warranty, per-lot count | inventory | existing | unchanged | none | NOT_IMPLEMENTED | new workflows |
| V9-12 | XLSX | inherited CSV | manager | existing | unchanged | NOT_IMPLEMENTED | XLSX |
| V9-13 | full RBAC | existing guards | role and permission | existing | inherited tests not rerun | PARTIALLY_IMPLEMENTED | exhaustive coverage |
| V9-14 | host regression | tools/verify_*.py | local | fixture | 69/69 actual host checks | TESTED_PASS | no Dart evidence |
| V9-15 | Flutter/device/build | VERIFY_AND_BUILD.ps1 | operator | test environment | not executed | IMPLEMENTED_UNVERIFIED | run 54 expected tests, strict analyzer and APK |


---
## Historical record (superseded where applicable)

# V8 current status — not production approved
- Exact corrected V7.0.1 operator test integrated; baseline 44 tests and debug build actually passed on operator device. Fixed report has no new strict analysis. New V8 49 Dart/Flutter tests expected (44 inherited, 5 new); not executed here.
- Six-step setup with secure checkpoint/resume and initial unit/zero wallet/optional section visibility. Only saved checkpoints restored; no password persisted; not full 16-function closure. YER only; custom fields, per-product units, taxes and payment rules configured after setup.
- Responsive role shells, scrollable role selector, constrained logins, grouped identity editor and font scale; actual POS PDF share action. Existing screens not all redesigned; full EN/LTR, accessibility, device render tests and complete invoice designer not closed. Existing reprints use historical financial/identity fields where present, current decorative footer; full historical layout/terms snapshot open.
- Financial and stock engines/schema V10 unchanged. Opening balances, complete historical accounting/FX, full financial statements, cash purchase refunds, printable vouchers, serial/warranty and per-batch inventory counts, XLSX and full RBAC remain open. No forced conversion or speculative financial changes.
- Release debug signing fallback removed, external credentials required. Actual Gradle release/debug builds and Android acceptance pending; keep original signing certificate and real data untouched. See ANDROID_RELEASE_SIGNING_GUIDE.md and ANDROID_DEVICE_ACCEPTANCE.md.
- 66/66 host checks passed (SQLite fixtures and source checks); no Flutter SDK/Dart/Android SDK/PowerShell here. No APK delivered. Do not claim commercial readiness.

---
## Historical record (superseded where applicable)

# V7.0.1 — current status
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.
See FINAL_CLOSURE_MATRIX.md and REMAINING_ISSUES.md. No new commercial requirements are claimed closed.

---

## Historical record — superseded where applicable

# V7 current closure
FINAL_CLOSURE_MATRIX.md is authoritative for V7; previous entries below describe earlier releases. Current remaining blockers in REMAINING_ISSUES.md.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

| Requirement | Status | UI / repository / table | Evidence |
|---|---|---|---|
| Dashboard and navigation preferences | IMPLEMENTED_UNVERIFIED | DisplayPreferencesScreen, StoreProvider, Home/More, store_settings | host key/schema check; Dart integration/widget tests written |
| Wizard review and validation | IMPLEMENTED_UNVERIFIED | FirstRunWizardScreen, existing auth/store_settings/users | manual test pending |
| CSV catalog creation/preview/template/export | IMPLEMENTED_UNVERIFIED | CatalogTransferScreen, CatalogCsv, ProductRepository, products/fields/history/audit | Dart tests written; no stock import/Excel |
| Trial movement report | IMPLEMENTED_UNVERIFIED | TrialMovementScreen, JournalRepository, retail_journal* | TESTED_PASS exact SQL on host; full ledger absent |
| DB/schema/toolchain/test preservation | TESTED_PASS | byte comparison with V5 | all earlier paths, all 31 test cases, database & Android files unchanged |
| Paid sales/tax/discount/mixed/refund | prior V5 TESTED_PASS specific tests only | existing SaleRepository and RefundRepository | V6 rerun pending |
| Serial/warranty/per-lot count | NOT_IMPLEMENTED | existing batch engine partial | blocked |
| Credit/collections/FX/opening balances/paid purchase refunds | NOT_IMPLEMENTED or partial legacy paths | existing accounting | blocked |
| Full redesign, localization, all RBAC, import/export Excel, invoice designer | PARTIALLY_IMPLEMENTED | existing source | blocked |
| Device migration, Android backup, performance, full E2E | NOT VERIFIED | — | pending |


---

## Historical record — superseded where applicable

# V5.0.0 current requirement matrix (supersedes prior status)

Status TESTED_PASS means the specific check named, not an entire feature. Source implemented is IMPLEMENTED_UNVERIFIED unless actual Dart/UI run. Earlier records are historical.

| Requirement | Status | UI | Service / domain | Existing tables | Test / limitation |
|---|---|---|---|---|---|
| Fully paid split cash + one wallet | IMPLEMENTED_UNVERIFIED | WorkerPosScreen, SalesScreen, WorkerMySalesScreen | SaleRepository.postSale, JournalRules | sales, payments, cashbox_transactions, wallet_transactions, retail_journals | v5 checkout test pending; SQL report tests pass |
| Fixed/percentage invoice discount and exclusive tax | IMPLEMENTED_UNVERIFIED | checkout confirmation, receipt | InvoiceRules, SaleRepository.postSale | sales, sale_items, retail_money_sales, retail_money_items | new Dart allocation test pending; actual SQL profit test pass |
| Exact partial/full return after discount/tax, split tender | IMPLEMENTED_UNVERIFIED | RefundScreen | RefundRepository.postRefund | returns, retail_refunds, retail_refund_lines, return_items, original payments, inventory | actual service tests pending; SQL pass |
| Prevent duplicate requests and transaction rollback | IMPLEMENTED_UNVERIFIED | POS, refund | postSale, postRefund | uuid/request_id, original journals | actual service tests pending; inherited SQL constraints pass |
| Count difference journal | IMPLEMENTED_UNVERIFIED | count screen | InventoryCountRepository.postCount, JournalRepository | inventory_counts/items/movements, journal pairs | Dart test pending; period SQL pass; no tracked lot count |
| Journal period and tax result | IMPLEMENTED_UNVERIFIED | JournalScreen | JournalRepository.period | existing journal/pairs | exact SQL test PASS; no opening balances |
| Cash/wallet/profit/list report SQL | TESTED_PASS | reports/sales lists | ReportRepository, SaleRepository | sales/items/refunds/payments | 3 new host cases pass; UI not verified |
| Customer contact updates preserve account values | IMPLEMENTED_UNVERIFIED | customer form | CustomerRepository | customers | source changed; no new service test |
| Report read restrictions and discount/adjustment permission | PARTIALLY_IMPLEMENTED | manager reports and POS | StoreProvider.requireManager, RetailRepository.require | users/user_permissions | new checkout authorization test pending; all-services RBAC incomplete |
| Dashboard period/comparison | IMPLEMENTED_UNVERIFIED | HomeScreen | ReportRepository | existing operational tables | SQL totals covered; Widget test pending |
| New store language/theme/font/background | IMPLEMENTED_UNVERIFIED | FirstRunWizardScreen | existing providers and first-manager service | store_settings, prefs, users | on-device setup/locale not run |
| Persist More menu order | IMPLEMENTED_UNVERIFIED | StoreIdentityScreen, MoreScreen | StoreProfile, StoreProvider | store_settings | new Dart test pending; no module toggle |
| All older files/tests/DDL preserved | TESTED_PASS | all | archive comparison | 55 tables V9 | byte comparison, 52 inherited host cases passed; no full functional claim |
| Encrypted backup | IMPLEMENTED_UNVERIFIED | existing backup UI | unchanged BackupCipher/RetailBackupRepository | existing schema/assets | V4.1.1 operator tests pass, V5 pending; Android pending |
| Serial/warranty/lot count/import export | NOT_IMPLEMENTED | — | — | unchanged | remaining |
| Credit/customer payment/paid purchase returns/FX/openings | NOT_IMPLEMENTED | — | — | unchanged | remaining |
| Full accounting, UI, RBAC, all business E2E | PARTIALLY_IMPLEMENTED | existing modules | integrated in slices | unchanged | production blocked |
| Flutter V5 verification | IMPLEMENTED_UNVERIFIED | project | VERIFY_AND_BUILD.ps1 | N/A | SDK unavailable |


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — Stabilization scope

See FINAL_REQUIREMENTS_MATRIX.md for the stabilization addendum and previous requirements. V9 schema and business repositories retained (backup change is braces only; decimal rules change is equivalent string formatting). No new feature closure claimed. All 161 prior diagnostic sites remediated in source, pending strict analyzer and test rerun. 52 host checks pass. Previous business blockers remain.

---

## Historical V4.1.0 record — superseded where applicable

# V4.1.0 — current update

Current V1–V4.1 consolidated status is FINAL_REQUIREMENTS_MATRIX.md; historical matrix below preserved for traceability. No unverified feature classified as fully tested.

---

## Historical baseline — V4 and earlier (not current status)

# V4 — مصفوفة الإغلاق (V1/V2/V3/V4)

الحالات الرسمية: NOT_IMPLEMENTED / PARTIALLY_IMPLEMENTED / IMPLEMENTED_UNVERIFIED / TESTED_PASS / TESTED_FAIL. TESTED_PASS هنا محصور بالاختبار المحدد على SQLite أو فحص الأرشيف، ولا يساوي قبول دورة تطبيق. جميع اختبارات Dart/Flutter والجهاز غير مشغلة. السجل التاريخي V1–V3 مرفق أدناه.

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


---

## V1–V3 historical reference

# تحديث V4.0.0 — الحالة الحالية

V4: المصفوفة الحالية ذات التصنيفات المطلوبة في FINAL_REQUIREMENTS_MATRIX.md. مصفوفة V1–V3 أدناه مرجع تاريخي لا تُستخدم لإثبات حالة V4.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# مصفوفة إغلاق المتطلبات — V1/V2/V3

أرقام V3 تشير إلى الأقسام والبنود الوظيفية؛ أوامر V1/V2 المناظرة مدمجة في نفس صفوف القبول. لا تعني «منفذ في المصدر» اجتياز الاختبار أو الجاهزية. كل الاختبارات SQL/مرجعية ما لم يُذكر خلاف ذلك.

| رقم | الوظيفة | حالة المصدر | ملفات | الشاشة | الخدمة | الجدول | الاختبار | النتيجة | القيود |
|---|---|---|---|---|---|---|---|---|---|
| 01/02 | حفظ المصدر والمعمارية | جزئي | database_helper.dart; features/retail | كل الأقسام | DatabaseHelper; repositories | كل الجداول | V7 migration; imports | SQL ناجح | لم توحد جميع الوحدات القديمة |
| 03.1 | نشاط مخصص وتبديل النشاط | منفذ موروث | retail_repository.dart; store_provider.dart | RetailCenterScreen | selectBusiness/addBusiness | retail_businesses; store_settings | V6 activity | SQL ناجح | خصائص نشاط كاملة غير منفذة |
| 03.2 | تعريف الحقول وتعديلها وتعطيلها | منفذ في المصدر | retail_repository.dart; retail_screens.dart | RetailCenterScreen | saveField | retail_fields; retail_field_history | V7 field history | SQL مرجعي ناجح | واجهة غير مختبرة |
| 03.3 | إلزام الحقول عند حفظ المنتج | منفذ في المصدر | product_repository.dart; products_screen.dart; retail_repository.dart | ProductDialog | saveValuesInTransaction | retail_fields; retail_field_values | V7 history; source wiring | SQL/ربط ناجح | Dart غير مشغل؛ المنتجات القديمة غير المعدلة قد تفتقر لقيم |
| 03.4 | قيم متعددة وتاريخ التغييرات | منفذ في المصدر | retail_screens.dart; retail_repository.dart | RetailProductScreen; FieldHistoryScreen | saveValues; fieldHistory | retail_field_values; retail_field_history | V7 field history | SQL ناجح | تاريخ قبل V7 غير موجود |
| 03.5 | متغير مستقل/باركود/سعر/مخزون | جزئي | retail_repository.dart | RetailProductScreen | addVariant | products; retail_variants | V6 variant | SQL ناجح | توليد كل التركيبات غير منفذ |
| 03.6 | البحث والتقارير حسب الحقول | جزئي | retail_repository.dart; worker_pos_screen.dart | POS; RetailFieldReportScreen | searchValues; fieldReport | retail_field_values | V6 field fixture | مرجعي | لا تصدير/فلاتر كاملة |
| 03.7 | الوحدات والتحويل والبيع بالوزن | جزئي | retail_rules.dart; worker_pos_screen.dart; purchase_form_screen.dart | POS; شراء | baseQuantity | retail_units; retail_product_units | V6 unit | SQL/مرجع ناجح | أصغر وحدة صحيحة فقط ولا snapshot شامل |
| 03.8 | تفعيل وظائف النشاط | ناقص | — | — | — | — | قبول نشاط | لم يشغل | لا إعداد لكل وظيفة |
| 04.1 | الدفعات والصلاحية والإنتاج وFEFO | ناقص | — | — | — | — | قبول أغذية | غير منفذ | مانع إنتاج |
| 04.2 | التسلسل والضمان | ناقص | — | — | — | — | قبول إلكترونيات | غير منفذ | مانع إنتاج |
| 04.3 | جرد كامل/تصنيفي وإلغاء وترحيل | منفذ في المصدر | inventory_count_repository.dart; inventory_count_screen.dart | InventoryCountScreen | start/record/post/cancel | inventory_counts; inventory_count_items; products; inventory_movements | V7 count cases | محاكاة SQL ناجحة | لا قيد خسارة/تكلفة مالي؛ الجهاز غير مختبر |
| 04.4 | حركة المخزون وتسويات وتالف وفقد | جزئي | retail_repository.dart; inventory_count_repository.dart | RetailProductScreen; InventoryCountScreen | adjustStock; post | inventory_movements | V7 count | SQL مرجعي | التالف المالي غير مكتمل |
| 04.5 | حد الطلب والراكد والأكثر والأقل | جزئي | reconciliation_repository.dart; report_repository.dart | المطابقة؛ تقارير | checks; getTopProducts | products; sales; sale_items | V7 actual queries | SQL ناجح | الراكد عداد فقط ولا أقل مبيعًا شامل |
| 05.1 | الدقة النقدية والترحيل والمطابقة | جزئي | retail_rules.dart; reconciliation_repository.dart | ReconciliationScreen | checks | retail_money_*; legacy | V7 actual queries | SQL ناجح | REAL باقٍ؛ لا تحويل شامل أو فروق تقريب معتمدة |
| 05.2 | البيع النقدي والشراء النقدي/الآجل | جزئي موروث | sale_repository.dart; purchase_repository.dart | POS; شراء | createSale; createPurchase | sales; purchases; payments; suppliers | V6 purchase/refund | مرجعي | المبيعات الآجلة للعميل غير مكتملة |
| 05.3 | دفع مختلط/جزئي وذمم عملاء | ناقص | customer_repository.dart | CustomerScreen | دليل العميل فقط | customers | قبول عميل | غير منفذ | لا مسار ذمة أو سداد كامل |
| 05.4 | الضرائب والخصومات | ناقص | — | — | — | tax_configs (موروث) | قبول ضريبة | غير منفذ | لا اعتماد على جدول فقط |
| 05.5 | مرتجعات بيع جزئية/كلية | جزئي موروث | refund_repository.dart; refund_screen.dart | RefundScreen | refund | returns; retail_refunds; retail_refund_lines | V6 refund | SQL مرجعي ناجح | فاتورة واحدة الدفع بلا ضريبة أو خصم |
| 05.6 | مرتجعات الشراء | ناقص | — | — | — | — | قبول مشتريات | غير منفذ | مانع إنتاج |
| 05.7 | المصروفات والإيرادات والخزنة والمحافظ | محسن جزئيًا | expense_repository.dart; cashbox_repository.dart; wallet_repository.dart | مصروفات؛ خزنة؛ محافظ | addExpense; deposit/withdraw | expenses; cashbox_transactions; wallets; wallet_transactions | قبول مالي | Dart غير مشغل | REAL باقٍ ولا دفتر أستاذ كامل |
| 05.8 | تحويل حسابات/تسويات/إقفال/كشف حساب | جزئي موروث | business_day_service.dart; repositories | شاشات الحسابات | مسارات موروثة | business_days; cashbox_transactions; wallet_transactions | قبول مالي | غير مختبر | لا إثبات قيد مزدوج أو إقفال شامل |
| 05.9 | تعدد العملات والقيد المزدوج | ناقص | — | — | — | currencies (موروث) | قبول محاسبي | غير منفذ | مانع إنتاج |
| 06.1 | البحث والباركود والوحدة والسلة | جزئي موروث | worker_pos_screen.dart | WorkerPosScreen | search; baseQuantity | products; retail_product_units | V6 units | مرجعي | لا كاميرا جديدة أو snapshot شامل |
| 06.2 | تعليق/استعادة/حفظ وذرية حذف السلة | منفذ في المصدر | held_cart_repository.dart; worker_pos_screen.dart; sale_repository.dart | POS | save/list/createSale | retail_held_carts; sales | V7 cart rollback | محاكاة SQL ناجحة | لا حجز؛ لا دفع محفوظ؛ لا واجهة حذف |
| 06.3 | طباعة ومشاركة الفاتورة | جزئي موروث | worker_pos_screen.dart; sales_screen.dart | POS; sales | PDF | sales; sale_items | قبول طابعة | غير مختبر | الطابعة والمقاسات غير محققة |
| 06.4 | منع التكرار وتجاوز المخزون | جزئي | sale_repository.dart | POS | createSale | sales; products; retail_held_carts | V7 cart; V6 duplicate | SQL ناجح | لا idempotency شامل لكل المعاملات |
| 07 | الأقسام الثلاثون | جزئي | FEATURE_PARITY_MATRIX.md | شاشات متعددة | مستودعات متعددة | كل الجداول | END_TO_END_TEST_MATRIX | لا تشغيل UI | راجع مصفوفة الأقسام |
| 08/09 | هوية وDesign System وتخصيص ولغات | جزئي | app.dart; store_profile.dart; retail_screens.dart | StoreIdentityScreen; شاشات جديدة | StoreProvider | store_settings | V1 theme tests | Dart غير مشغل | لا إعادة تصميم كاملة أو LTR/خطوط/اختصارات |
| 10 | لوحة تحكم ومؤشرات وتقارير فعلية | جزئي | home_screen.dart; report_repository.dart; reconciliation_repository.dart | Home; مطابقة | checks; reports | sales; products; expenses; wallets | V7 queries | SQL ناجح | لوحة التحكم نفسها لم تعد هندستها |
| 11.1 | RBAC داخل الخدمات | جزئي | retail_repository.dart; expense_repository.dart; cashbox_repository.dart; wallet_repository.dart; attendance_repository.dart | RetailPermissionsScreen | require; setPermission | user_permissions; users | V6 permissions | SQL مرجعي | القراءات وكامل خدمات قديمة غير محمية |
| 11.2 | كلمات مرور وجلسة ومحاولات | محسن في المصدر | password_hasher.dart; session_manager.dart; login_throttle.dart; auth_service.dart | login | reserve; saveSession | store_settings; users; secure storage | V6 PBKDF2 | مرجعي؛ Dart غير مشغل | لا مقاومة تعديل محلي أو انتهاء فوري لكل UI |
| 11.3 | سجل تدقيق | جزئي | reconciliation_repository.dart; retail_repository.dart | ReconciliationScreen | audit | audit_logs | V7 actual queries | SQL ناجح | لا منع العبث أو تغطية كل العمليات |
| 12.1 | نسخة مشفرة وفحص واستعادة V6/V7 | منفذ في المصدر | backup_cipher.dart; backup_repository.dart; backup_screen.dart | RetailBackupScreen | encrypt/decrypt/restore | كل الجداول؛ store_brand | V7 backup/crypto | SQL + Python مرجع ناجح | لا تشغيل مكتبة Dart أو Android |
| 12.2 | كل الصور والأصول والإعدادات الخارجية | جزئي | backup_repository.dart | RetailBackupScreen | capture | store_brand | V7 backup | SQL فقط | صور خارجية وSecureStorage/Prefs غير مشمولة |
| 13 | سلامة البيانات والأداء وعدم اتصال | جزئي | closure_schema.dart; database_helper.dart | كل الأقسام | SQLite | كل الجداول | V7 migration | SQL ناجح | أداء الجهاز لم يقس؛ Offline مصدر فقط |
| 14 | Unit/Widget/Integration/Build | جزئي | tools; test; VERIFY_AND_BUILD.ps1 | — | — | اختبارات fixture | verify_* | 31 اختبار مضيف ناجح | لم يشغل Flutter أو APK |
| 15/16 | مصفوفة وتوثيق وتسليم | منفذ | docs; README; VERIFY_AND_BUILD.ps1 | — | — | — | ZIP integrity | فحص الأرشيف عند التسليم | ليس اعتماد إنتاج |
