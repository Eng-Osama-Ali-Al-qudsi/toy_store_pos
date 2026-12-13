# V9.1.1 — Stabilization overlay (original 33-section matrix retained below)

| Requirement | Files | Status | Evidence / limits |
|---|---|---|---|
| Original V9.1.0 source integrity | FILE_MANIFEST.tsv | TESTED_PASS | 342/342 verified |
| Picker syntax and features | appearance_picker.dart | IMPLEMENTED_UNVERIFIED | Lexical check pass; new widget test not run |
| Wallet syntax / existing operations | wallets_screen.dart | IMPLEMENTED_UNVERIFIED | Lexical check pass; existing repositories unchanged; runtime pending |
| Four const diagnostics | app.dart | IMPLEMENTED_UNVERIFIED | Source fix; strict analyzer pending |
| Display draft/cancel regression | display_preferences_screen.dart; v6_display_widget_test.dart | IMPLEMENTED_UNVERIFIED | Stable keys, explicit Arabic locale, preview toggle and cancellation; test not run |
| Delimiter regression | verify_release_v911.py | TESTED_PASS | 150 Dart files; original patterns detected |
| Inherited host suite | tools/verify_*.py | TESTED_PASS | 75/75 incl. 73 inherited |
| Flutter 59 cases / build / runtime | VERIFY_AND_BUILD.ps1 | IMPLEMENTED_UNVERIFIED | No SDK here; run locally |
| Full FUTURE 2040 closure | Existing V9.1 matrix | PARTIALLY_IMPLEMENTED | No scope expansion in patch; outstanding items retained |

---

## Historical record (not current verification evidence)

# V9.1.0 — مصفوفة الأقسام 33

| Order | Requirement | Files / service | Permission | Data | Verification | Status | Remaining |
|---|---|---|---|---|---|---|---|
| 01 | نطاق الإصدار | V9.1 source, same engine | Existing gates | V11 | Scope/byte comparison | PARTIALLY_IMPLEMENTED | Full UX closure not achieved. |
| 02 | اعتماد المصدر | app.dart; RetailDesign.scaleTheme | Existing | No DDL | V9 312 hashes; scale test pending | PARTIALLY_IMPLEMENTED | No V9 local verification transcript. |
| 03 | الصور المرجعية | Home, DisplayPreferences, StoreIdentity, attendance | Existing | Existing settings | Source defects addressed; no visual comparison | PARTIALLY_IMPLEMENTED | Reference designs not all recreated. |
| 04 | فلسفة التصميم | RetailMetricBanner, RetailTrend, AppearancePicker | Existing | Read-only UI | Source only | PARTIALLY_IMPLEMENTED | Not global visual transformation. |
| 05 | Design System | RetailDesign / app.dart / RetailShell | Existing | No new storage | Theme test pending | PARTIALLY_IMPLEMENTED | Legacy widgets not all standardized. |
| 06 | التباين والخط | app.dart + chips/segments; explicit labels | Existing | StoreProfile | New Dart contrast/scale tests pending | IMPLEMENTED_UNVERIFIED | Targeted fix; all explicit styles unverified. |
| 07 | استوديو المظهر | AppearancePicker; StoreIdentityScreen; StoreProvider.save | Manager | store_settings | Inherited receipt test + new scale test pending | PARTIALLY_IMPLEMENTED | No favorites/recent/full live app preview. |
| 08 | المستخدم والجلسة | SessionManager; both AuthService; UsersScreen | Account auth / manager log | SecureStorage + audit_logs | New attribution test prepared | PARTIALLY_IMPLEMENTED | No remote revoke, unified login or comprehensive active-session tracking. |
| 09 | الحضور | AttendanceRepository; worker/manager screens | Own checkIn/out; manager policy | attendance, store_settings | Host SQL fixture 9 hours PASS; Dart service test pending | IMPLEMENTED_UNVERIFIED | Manual review needed after crash; overnight allocation by start date. |
| 10 | نسب المعاملات | SaleRepository; RetailRepository.audit; UserRepository.activitySql | Current actor / manager report | sales.sold_by, audit_logs | Actual SQL PASS; new Dart credit/actor test pending | PARTIALLY_IMPLEMENTED | Not all legacy operations have session-linked audit. |
| 11 | إدارة المستخدمين | UsersScreen, UserRepository | Manager | users, attendance, sales, audit_logs | Actual activity SQL PASS | PARTIALLY_IMPLEMENTED | Full detail and session revocation absent. |
| 12 | العملاء والآجل للعامل | WorkerMore, CustomerCredit, WorkerPos; CreditRepository | Explicit view/create/collect grants | Existing credit V10 / sales / stock / journal | Actual Dart 10k scenario prepared | PARTIALLY_IMPLEMENTED | Worker add/edit and statement sharing not completed. |
| 13 | لوحة التحكم | HomeScreen, RetailTrend, ReportRepository | Existing manager | Actual sales report rows | Source only | PARTIALLY_IMPLEMENTED | Not all requested charts/indicators. |
| 14 | POS | WorkerPos preselection + existing checkout | createSale + credit gates | Existing cart/sale/credit | Dart scenario pending | PARTIALLY_IMPLEMENTED | Full product/cart redesign not complete. |
| 15 | المحافظ | WalletsScreen and existing WalletRepository | Existing | wallets | Source only | PARTIALLY_IMPLEMENTED | No new transfers/detail redesign. |
| 16 | الخزنة | CashboxScreen and existing repository | Existing | cashbox_transactions | Source only | PARTIALLY_IMPLEMENTED | Full period reports and matching UI not new. |
| 17 | المصروفات | ExpensesScreen and existing ExpenseRepository | Existing | expenses | Source only | PARTIALLY_IMPLEMENTED | No new category chart/attachments. |
| 18 | التقارير | ReportsScreen, HomeScreen, UserRepository | Existing / manager analytics | Existing report sources | Actual user SQL PASS | PARTIALLY_IMPLEMENTED | Not every report or print/export redesigned. |
| 19 | التنقل | RetailShell, app.dart | Existing routes | None | Existing V8 widget test pending rerun | PARTIALLY_IMPLEMENTED | Material active animation, not full custom bar. |
| 20 | الحركات | RetailDesign.motion / role / reports / shell | Existing | None | Source only | PARTIALLY_IMPLEMENTED | No full app-wide motion/haptics. |
| 21 | الأيقونة | Android mipmaps, adaptive XML, Flutter splash | None | Bundled assets | PNG dimensions/XML TESTED_PASS | IMPLEMENTED_UNVERIFIED | Device mask and Gradle not tested. |
| 22 | جميع الشاشات | COMPLETE_SCREEN_INVENTORY.md | Existing / new grants | Existing | Per-file source diff | PARTIALLY_IMPLEMENTED | No full visual/function verification. |
| 23 | تجربة إدارة المتجر | Customer/attendance/finance paths above | Existing | V11 | Source only | PARTIALLY_IMPLEMENTED | All workflows not completed or tested. |
| 24 | أحجام الشاشات | RetailWorkspace / scrollable list / shell | None | None | Source only | PARTIALLY_IMPLEMENTED | 320–1024 rendered matrix pending. |
| 25 | اللغة والوصول | RetailLabel / picker / font helpers | None | Existing | Source only | PARTIALLY_IMPLEMENTED | Full English and screen-reader coverage absent. |
| 26 | الأداء والاستقرار | Reduced motion / scrollables / mounted checks | Existing | SQLite | Host suite | PARTIALLY_IMPLEMENTED | Profiling and async race/device tests pending. |
| 27 | حماية البيانات | V11 DDL unchanged; existing backup | Existing manager | All prior tables | Protected bytes + host tests PASS | PARTIALLY_IMPLEMENTED | Production Android restore unverified. |
| 28 | قبول Android | ANDROID_RUNTIME_TEST_REPORT.md | Existing | Isolated test store | No SDK / not run | NOT_IMPLEMENTED | No actual Android acceptance. |
| 29 | الاختبارات الآلية | test/v91_experience_test.dart; tools/verify_release_v910.py | Fixture actors | Test SQLite only | 73 host PASS; 58 expected Flutter unrun | PARTIALLY_IMPLEMENTED | No golden/full UI integration execution. |
| 30 | مصفوفة الشاشات | COMPLETE_SCREEN_INVENTORY.md | Documented only | Existing | Source comparison | PARTIALLY_IMPLEMENTED | No every-button runtime evidence. |
| 31 | حزمة واحدة | Full source ZIP, no patches | None | None | Archive CRC/hash verification | TESTED_PASS | Packaging only; not functional acceptance. |
| 32 | التوثيق | docs/ + VERIFY_AND_BUILD.ps1 | None | None | Source reports present | PARTIALLY_IMPLEMENTED | No runtime evidence invented. |
| 33 | الأمر التنفيذي | Full source with actual changes | Existing/new explicit grants | V11 | Host tests and source preservation | PARTIALLY_IMPLEMENTED | Full commercial/visual closure not achieved. |

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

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
See FINAL_CLOSURE_MATRIX.md, STABILIZATION_V701.md and REMAINING_ISSUES.md. The scope of this patch is solely stabilization; existing commercial requirements retain their unresolved limits.

---

## Historical record — superseded where applicable

# V7 current status
Read FINAL_CLOSURE_MATRIX.md for requirement-level status, sources, screens, permissions, tables, tests and limitations. V7 implements new credit cycles in source, no Flutter verification here. Not all requests closed.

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

# V4.1.1 stabilization addendum (takes precedence over historical verification status)

| Requirement | Status | Evidence / scope |
|---|---|---|
| Exact baseline evidence | TESTED_PASS | 7 ZIP entries verified and matched to standalone report |
| All 161 reported analyzer locations | IMPLEMENTED_UNVERIFIED | Source remediated; diagnostic TSV; strict analyzer pending |
| FFI compile incompatibility | IMPLEMENTED_UNVERIFIED | Exact dev dependency pins; pub get and Dart tests pending |
| Theme/language no regression | IMPLEMENTED_UNVERIFIED | RadioGroup conversion in manager and worker; widget regression written |
| Existing source and DB migration retention | TESTED_PASS | Original paths retained; DB helper/schema unchanged byte for byte, 52 host checks passed |
| Build configuration retention | TESTED_PASS | Android/iOS files unchanged; new build unverified |
| All Dart tests pass | IMPLEMENTED_UNVERIFIED | No tests removed; actual service tests still pending |
| APK success for V4.1.1 | NOT_IMPLEMENTED | No build executed here; operator V4.1.0 build succeeded |
| Zero analyzer diagnostics for V4.1.1 | IMPLEMENTED_UNVERIFIED | No fresh analyzer run |

All existing business feature statuses below remain inherited. No new commercial functionality or historical financial migration in this patch. Correct V4.1.0 local evidence supersedes earlier statements about missing V4 evidence for the latest baseline. No production approval.

---

## Historical V4.1.0 record — superseded where applicable

# V4.1 — current closure matrix (V1–V4.1)

Statuses: NOT_IMPLEMENTED, PARTIALLY_IMPLEMENTED, IMPLEMENTED_UNVERIFIED, TESTED_PASS, TESTED_FAIL. TESTED_PASS limited to named host check, not Flutter. Historical V4 requirements retained in `FINAL_REQUIREMENTS_MATRIX_V4_BASELINE.md`; prior V1–V3 matrix remains in REQUIREMENTS_CLOSURE_MATRIX.md. No claim of complete sections.

| Order/topic | Status | Screen | Service / files | Data | Evidence / remaining |
|---|---|---|---|---|---|
| 01–02 baseline/preservation | TESTED_PASS | root | archive, DatabaseHelper | toy_store.db | all original files retained; exact migration SQL tests; behavior unverified |
| 03 analyze/lifecycle | PARTIALLY_IMPLEMENTED | purchase detail/categories/dropdowns | route_guard, UI, VERIFY_AND_BUILD | — | source fixes; wrong V4 log; strict analyzer not run |
| 04 precise historical money/opening | PARTIALLY_IMPLEMENTED | ReconciliationScreen | RetailRules, ReconciliationRepository | retail_money_*, REAL | host migration retains rows; no opening conversion, precision scale 2 |
| 04 journal/account activity | PARTIALLY_IMPLEMENTED | JournalScreen / account detail | JournalRepository | journals, pairs | actual SQL host pass; no full ledger/opening, no full balance sheet or income statement; unknown clearing |
| 04 purchases cash/credit | IMPLEMENTED_UNVERIFIED | PurchaseForm/Detail | PurchaseRepository | purchases, supplier_debts, journals | V4 inherited, no local app run |
| 04 purchase return | PARTIALLY_IMPLEMENTED | PurchaseDetail/Purchases/Reconciliation | PurchaseReturnRepository.post | retail_purchase_returns, purchases, supplier_debts, suppliers, products, batches, journals | exact DDL guard/queries host pass; Dart tests pending; only credit <= debt, V8 posted, matched original cost |
| 04 supplier payments/edit | PARTIALLY_IMPLEMENTED | Supplier screens | SupplierPaymentRepository, SupplierRepository.updateContact | supplier_debts, suppliers | actual edit Dart test written; opening values retained, not reconstructed; manual debt legacy API unposted |
| 04 sales/returns | PARTIALLY_IMPLEMENTED | POS/RefundScreen | SaleRepository, RefundRepository | sales,payments,refunds,journals | legacy single cash/wallet only; no full Flutter verification |
| 04 customer credit/mixed/partial payment | NOT_IMPLEMENTED | CustomerScreen directory only | — | customers | no financial receivables or settlement |
| 04 taxes/discounts/FX | NOT_IMPLEMENTED | POS | — | legacy configuration | no supported tax or discount checkout, no FX |
| 04 income/expenses/cash/wallet/closing | PARTIALLY_IMPLEMENTED | manager reports | existing repos & JournalRepository | wallets,cashbox,expenses,business_days | V4 posting partial; no complete transfers/closing or classification |
| 05 batches, FEFO, expiry | IMPLEMENTED_UNVERIFIED | BatchScreen/Purchase/WorkerPos | BatchRepository | batch_* | V8 SQL/FFI written, V9 original lot return; no serial/warranty or per-lot count |
| 05 bulk variant sale price/minimum/barcodes | IMPLEMENTED_UNVERIFIED | RetailProductScreen | RetailRepository, ProductRepository | products, retail_variants, audit_logs | new FFI test written; no bulk stock changes or purchase price update; legacy duplicates retained |
| 05 fields & reports/import/export | PARTIALLY_IMPLEMENTED | RetailCenter/product/field report | RetailRepository | retail_fields,values,history | inherited; full import/export/filter not completed |
| 05 inventory/count/cost | PARTIALLY_IMPLEMENTED | InventoryCountScreen | InventoryCountRepository, BatchRepository | inventory_movements,counts | V4 preserved; nonbatch valuation and journal for count not complete |
| 06 all screens/design | PARTIALLY_IMPLEMENTED | all MaterialApp inheriting theme | app.dart, StoreProfile; new screens | store_settings | central theme, not full redesign; no device tests |
| 07 customization | PARTIALLY_IMPLEMENTED | StoreIdentityScreen | StoreProvider, StoreProfile | store_settings | font/background/card/button; no full module toggling, icons, invoice, dashboard order or currencies |
| 08 setup | PARTIALLY_IMPLEMENTED | FirstRunWizardScreen | AuthService/StoreProvider | users, settings | inherited; language/payment/module setup not complete |
| 09 security | PARTIALLY_IMPLEMENTED | manager reads & edits | requireManager, RetailRepository, supplier/product/purchase repos | users, audit_logs | more service guards; RBAC all services and old route permission UI still incomplete |
| 10 backup | IMPLEMENTED_UNVERIFIED | RetailBackupScreen | RetailBackupRepository, BackupCipher | all tables + managed PNG | SQL roundtrip host; FFI encrypted restore, corrupt, wrong password, V8 adapter written; Android no run, no full external assets or physical backup encryption |
| 11 dependency/toolchain | TESTED_PASS | script | Android config/lock comparison | — | unchanged config and lock; not proof of actual compatibility |
| 12 activity acceptance | PARTIALLY_IMPLEMENTED | POS & product | existing engines | business/field/unit tables | no end-to-end Flutter test for each activity; serial & tax missing |
| 13 tests | TESTED_PASS | host only | tools/verify_*.py | SQLite | 49/49 host; 8 new Dart tests written not executed, no APK |
| 14–15 delivery | TESTED_PASS | ZIP | docs/manifest | — | file/hash/CRC check; not production approval |
