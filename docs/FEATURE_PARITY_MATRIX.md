# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 source-level parity
All V6 source paths remain and original test files are byte-identical. Only files identified in FILE_MANIFEST.tsv changed. New credit path is additive; legacy paid sale/refund behavior retained, tested only on V6 local baseline and host SQL in V7. No claim of all-button parity. UI inventory includes unchanged sections. See FINAL_CLOSURE_MATRIX.md for current status.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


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

# V4.1.0 — current update

V4.1 changes purchase details/list, supplier editing, variant management, journal reports, store identity and backup. All V4 paths retained, behavior not proven for unchanged screens. Detailed current statuses in FINAL_REQUIREMENTS_MATRIX.md.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: التغيير الوظيفي الجديد في POS والمبيعات والمرتجعات والمشتريات والمنتجات والمتغيرات والمخزون والمصروفات والخزنة والمحافظ والموردين والتقارير والهوية والتخصيص والنسخ. حصر جميع الشاشات في UI_SCREEN_INVENTORY.md؛ حالة كل مطلب في FINAL_REQUIREMENTS_MATRIX.md. لا اختبار UI للأقسام الثلاثين.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7 مصفوفة الأقسام أدناه إضافة إلى مصفوفة V2 التاريخية؛ المحافظة على المسارات لا تعني تكافؤ السلوك. REQUIREMENTS_CLOSURE_MATRIX.md يغطي القيود والاختبارات.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Feature parity and verification matrix

All 192 baseline files were retained by path (manifest records modified and added files). File retention does not establish behavioral parity. Host tests cover DDL and source wiring, not full Flutter UI. Original features below remain in existing modules; all require local regression test.

| Feature | Before → after | UI → service/database | Verification |
|---|---|---|---|
| Start, first run, role and login | preserved; auth hash upgrade and business mapping | shared screens → auth/store_provider → users/settings | host schema, Dart tests pending |
| Identity/settings | V1 preserved; dynamic activity sync | settings/store_identity → StoreProvider → store_settings + businesses | host migration; device pending |
| Dashboard/home | preserved, core reports net partial refund | home_screen → ReportRepository → sales/items/returns | source review; device pending |
| Products/categories | retained, menu new field/variant/unit/stock | products_screen → ProductRepository/RetailRepository → products, categories, retail_* | SQL variant/field guards; UI pending |
| POS/barcode | retained; base unit conversion and field search | worker_pos → SaleRepository/RetailRules → sales/payments/movements | SQL constraints; Dart pending |
| Sales/printing | preserved, refund detail action | sales_screen → RefundRepository → returns/refund_lines, stock, cash/wallet | host rollback/over-return; UI pending |
| Purchases | retained, new financial posting and units | purchase form/detail → PurchaseRepository → purchases, debts/payments, stock | host posting marker; device pending |
| Suppliers | retained, debt allocations for new orders | supplier payment screen → SupplierPaymentRepository | host schema only; device pending |
| Customers | previously repo only; directory added | more → customer_screen → CustomerRepository → customers | source check only |
| Cashbox/wallets | legacy screens preserved; new flows post same tables | repositories → cashbox_transactions/wallet_transactions | host schema; device pending |
| Expenses | original screen/repo preserved | expenses_screen → ExpenseRepository | regression pending |
| Employees | existing management, safer reset and grant/deny sale | users_screen / RetailPermissions → UserRepository/RetailRepository | SQL permissions; UI pending |
| Attendance | original screen/repo preserved | attendance → AttendanceRepository | regression pending |
| Reports | preserved, partial return aggregate changes, new field report | report_repository / RetailFieldReport | query review, no UI verification |
| Backup | V1 pre-upgrade backup preserved; V6 snapshot UI added | RetailBackupScreen → RetailBackupRepository → all tables/managed assets | host logical restore simulation; device pending |
| Worker profile/expenses/settings/sync | original files preserved | worker module | regression pending |

No complete per-button acceptance claim; review every screen and actual accounting with synthetic cases before production.


## 30 قسمًا — حالة V3 الفعلية

| # | القسم | شاشة/ملف | حالة التغيير | اختبار تطبيق |
|---|---|---|---|---|
| 1 | شاشة البداية | splash_screen.dart | موروثة؛ جلسة منتهية تتطلب الدخول | لم يشغّل |
| 2 | الإعداد الأولي | first_run_wizard_screen.dart | موروث؛ مصدر النشاط نفسه | لم يشغّل |
| 3 | الدخول | manager_login_screen.dart; worker_login_screen.dart | حد المحاولات والجلسة؛ مصدر فقط | لم يشغّل |
| 4 | لوحة التحكم | home_screen.dart; manager_dashboard_screen.dart | لم تعد هندستها؛ مطابقة منفصلة | لم يشغّل |
| 5 | المبيعات | sales_screen.dart | مرتجع موروث؛ لم تُعد تصميمها | لم يشغّل |
| 6 | POS | worker_pos_screen.dart | تعليق واستعادة؛ تحقق مخزون وذرية | لم يشغّل |
| 7 | الفواتير | worker_pos_screen.dart; sales_screen.dart | موروثة؛ طباعة غير مختبرة | لم يشغّل |
| 8 | المرتجعات | refund_screen.dart | موروثة ضمن حدود V6 | لم يشغّل |
| 9 | المنتجات | products_screen.dart | حفظ الحقول المطلوبة مع البطاقة | لم يشغّل |
| 10 | التصنيفات | store_identity_screen.dart | موروثة؛ لا تغيير تصميم | لم يشغّل |
| 11 | الأنشطة | retail_screens.dart | نشاط مخصص موروث | لم يشغّل |
| 12 | الحقول | retail_screens.dart | اختيار متعدد وسجل تاريخ | لم يشغّل |
| 13 | المتغيرات | retail_screens.dart | وراثة الحقول؛ لا مولد التركيبات | لم يشغّل |
| 14 | الوحدات | retail_screens.dart; purchase_form_screen.dart | تحويل V6 موروث | لم يشغّل |
| 15 | المخزون | retail_screens.dart | جرد وتدقيق؛ لا دفعات/تسلسل | لم يشغّل |
| 16 | الجرد | inventory_count_screen.dart | جلسة كاملة/تصنيفية وعد وترحيل | لم يشغّل |
| 17 | المشتريات | purchase_form_screen.dart; purchases_screen.dart | مسار V6 موروث؛ لا مرتجع شراء | لم يشغّل |
| 18 | الموردون | suppliers_screen.dart; supplier_payment_screen.dart | مسار V6 موروث؛ لا تدقيق شامل | لم يشغّل |
| 19 | العملاء | customer_screen.dart | دليل فقط؛ لا ذمة مكتملة | لم يشغّل |
| 20 | المصروفات | expenses_screen.dart; worker_expenses_screen.dart | حراسة ورفض رصيد سالب وضغط متكرر | لم يشغّل |
| 21 | الإيرادات | cashbox_screen.dart | مسار قديم؛ لا دفتر أستاذ | لم يشغّل |
| 22 | الخزنة | cashbox_screen.dart | حراسة إيداع وسحب | لم يشغّل |
| 23 | المحافظ | wallets_screen.dart; wallet_detail_screen.dart | حراسة إيداع وسحب | لم يشغّل |
| 24 | الموظفون | users_screen.dart | موروثة؛ صلاحيات محدودة | لم يشغّل |
| 25 | الحضور | attendance_screen.dart; worker_attendance_screen.dart | معاملات ومطابقة هوية | لم يشغّل |
| 26 | التقارير | reports_screen.dart; reconciliation_screen.dart | مطابقة فعلية منفصلة؛ التقارير القديمة جزئية | لم يشغّل |
| 27 | الصلاحيات | retail_screens.dart | إدارة البيع/المصروف/الحضور/الانصراف | لم يشغّل |
| 28 | التدقيق | reconciliation_screen.dart | عرض آخر 200 سجل دون أسرار | لم يشغّل |
| 29 | النسخ | backup_screen.dart | تشفير V7 ومواءمة V6؛ غير مختبر على الجهاز | لم يشغّل |
| 30 | الإعدادات | settings_screen.dart; store_identity_screen.dart | روابط مركز المحركات؛ لا تخصيص شامل | لم يشغّل |
