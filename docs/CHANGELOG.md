# V9.1.1 - Local Verification Update

- Resolved appearance picker intrinsic layout regression.
- Passed the focused picker regression test.
- Passed Flutter analysis with zero issues.
- Passed all 59 Flutter tests.
- Preserved existing picker behavior and business logic.
- See [Local Verification](VERIFICATION_V911_LOCAL.md).

---

# 9.1.1+15 — Stabilization
- Fixed malformed appearance picker TextField and wallet add dialog closures.
- Applied four const corrections; stable display editor keys; corrected Arabic/lazy scrolling and cancellation assertions.
- Added picker regression and source delimiter checks; 75 host tests passed. 59 Flutter cases expected, not executed here. No DDL, dependency or commercial engine changes.

---

## Historical record (not current verification evidence)

# V9.1.0 — التغييرات

V9.1.0: safe font scaling and state-specific contrast; HSV picker and coordinated presets; navigation contrast and reduced motion; authenticated session audit and attendance policy; explicit worker customer credit and collection grants with existing transaction engine; selected financial summaries and manager user activity; native storefront icon assets; four new Dart and four host tests. No new schema or dependency.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
9.0.0+13: adaptive contrast, shared status and responsive forms, presentation snapshot V11, receipt PDF preview, secure appearance checkpoint, display shortcut preview. 69 host checks, new Dart tests not run.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7.0.1+11 — patch only
Stable keys on the existing receipt editor and regression-test repair: explicit preview, scroll back, default reset, cancellation, reopened original identity and zero persistence calls. No business features, migrations, dependencies or native changes. Verification script adds focused test. 63 host tests pass; 44 Flutter cases retained and unrun here.

---

## Historical record — superseded where applicable

# V7.0.0+10
Added integrated credit sale/deposit, debt terms/limits/receipt allocation and refunds, customer account/ledger/overdue, manager credit access, new reports/dashboard metric, customer balance guard, receipt message preview/reset, V10 backup and reconciliation. Added V10 additive schema and tests; preserved previous files, dependency lock and native config. Runtime verification pending; scope incomplete.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5.0.0+8 — actual source changes

# V5 integration architecture

Existing Provider + SQLite preserved. Checkout dialog calculates from `InvoiceRules` pure domain; repository recalculates independently. `SaleRepository.createSale` -> database transaction -> `postSale` (shared by actual Dart tests) -> stock and FEFO, existing payment rows, `JournalRules.settlement` and `JournalRepository.post`, audit and held-cart deletion. `RefundRepository.refund` -> transaction -> `postRefund`; uses original line/tender snapshots and cumulative allocations. `InventoryCountRepository.post` -> `postCount` -> actual stock adjustment plus journal. `ReportRepository` and `SaleRepository` queries remain read models. No second ledger or inventory. `StoreProfile` and Provider carry persisted menu settings. This is targeted integration, not a full architecture rewrite or universal dependency injection. See matrix and finance policy.

# V5 — actual UI changes and limitations

Worker POS (also used for manager sales) confirmation has fixed/percent discount, exclusive tax, actual cash+selected wallet tender, live totals, invalid-input feedback. Manager or explicit apply_discount permission required in service. Sales and worker invoice lists/reprints display mixed tender and money adjustments. Refund screen explains net/tax basis. Manager dashboard has day/7/30/365-day filters, equal previous-period comparison, latest 14 active sales dates with actual values and scope label, stale async request guard. Current stock/cash/wallet figures remain current. Journal screen supports date range on activity results. Setup now has language/theme, Cairo/system font, three backgrounds and three brand colors; locale/theme preferences apply immediately, profile/first manager use existing atomic write, no forced onboarding for old stores. Store identity adds reorderable More menu via up/down controls, persisted under `manager_menu_order` in existing settings. Invalid/duplicate keys discarded, missing sections appended; no section hidden or disabled. Live preview remains existing profile preview and draft order. No complete redesign of every screen, full translation, tablet/accessibility verification, invoice layout designer, dashboard widget reorder/disable or per-product feature flags in V5. No claimed UI screenshot or device result.

# V5 — sales, refunds and ledger policy

The existing SaleRepository and RefundRepository own the same SQLite transaction as inventory, lots, audit, cashbox and wallet updates. No parallel stock or financial database. `InvoiceRules` uses integer minor units (2 decimals, BigInt intermediate multiplication) for per-invoice discount and exclusive tax after discount; fixed amounts or percentages to 2 decimal places, 0–100% for rates, round half-up at invoice level. Discount allocated by gross share; tax allocated by net share; final cents allocated cumulatively. Net sales = gross - discount; collected amount = net sales + tax. Tax payable 2100:SALES_TAX is not revenue. Product COGS follows existing purchase snapshot or FEFO lot cost. Original line snapshots are never changed on returns. A refund returns exact cumulative share of each line's net and tax; cumulative payment shares prevent penny drift and exceeding original cash or wallet tender. Refund requires available original tender balances and manager; rejects legacy unjournaled adjusted/mixed invoices, mismatched payments or line values and legacy untracked returns. Only fully paid sales supported, with cash, one wallet or cash plus one wallet. No customer debt, partial payment of an outstanding receivable, multiple wallets, tax inclusive mode, per-item discretionary discounts, rate tables, FX or currency conversion. Current sale discount/tax are whole invoice; no fiscal/legal tax validation.

Journal records both actual tender entries, net revenue, tax payable and once-only COGS, and reversing entries for returns; old unjournaled sales refund via suspense. Inventory count differences at existing product purchase price are posted to stock gain/loss and inventory using the same transaction, tracked lots still guarded. No backfill; prospective journal results for selected dates, classified movements only; not a statutory trial balance or income statement. Legacy REAL compatibility balances remain; no forced rounding or historical conversion. Sales reports use sale cohort (date of original sale) and deduct all related refunds; ledger period uses posting date. Current cash/inventory/wallet balances are not historic period-end balances. Full accounting reconciliation before production remains mandatory.

Example synthetic acceptance: gross 30.00, discount 3.00, tax 2.70, total 29.70; cash 10.00 and wallet 19.70; 3 units at cost 4.00 each. Refund one unit: 9.90 total, cash 3.33 and wallet 6.57; remaining revenue 18.00 excluding tax, tax 1.80, cost 8.00, gross profit 10.00; remaining collected 19.80. Return remaining two units to fully reverse balances and stock. Actual report SQL tested on host; Dart transaction test written, not run.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1+7 — stabilization only

- Address all 161 logged analyzer locations in source (154 info / 7 warnings); no suppressions, no feature deletion.
- Pin FFI test dependencies 2.3.5 + sqlite3 2.9.4 to correct the v3 API incompatibility.
- Protect async dialogs/loaders, use RadioGroup and TableHelper, const PDF styles, remove only unused declarations, maintain values and translations.
- Add targeted radio settings widget regression and three host checks; 52 host tests pass. Flutter checks pending.
- V9 database and platform toolchain unchanged; verify script records resolved lock and produces evidence ZIP.

---

## Historical V4.1.0 record — superseded where applicable

# V4.1.0 — current update

4.1.0+6: additive DB V9; supplier credit note, supplier contact financial-field preservation, variant bulk sale prices/reorder point and unique internal barcode, account drilldown, backup V9/adapters/failed-restore asset cleanup, profile font/background, source lint fixes and evidence-capturing PowerShell script. No dependency version changes.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4.0.0+5: SQLite V8، قيد مزدوج لحركات جديدة محددة، دفعات FEFO واستهلاك/مرتجع/إتلاف، تقرير الصلاحية، توليد متغيرات، UUID POS، تعزيز حراسة قراءات الفواتير والمحافظ، أشكال الهوية، توافق نسخ V6/V7/V8، اختبارات مضيف وDart جديدة غير مشغلة.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V3.0.0+4 / DB V7: field history and atomic product validation, multi-select, held carts, original count workflow, actual reconciliation queries, audit viewer, protected expense/cash/wallet/attendance writes, local attempt throttle and session expiry, authenticated backups, host tests and documentation. No production approval.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Changelog

## 2.0.0 — source candidate
- V6 additive schema: unlimited activity registry, typed field definitions/values, variant mappings, units, exact sale/purchase snapshots, refund tables and DB constraints.
- Settings retail center; product dynamic detail; custom field image selection/search/report; normalized unit quantity in POS and purchase.
- Refund workflow, purchase financial posting for new orders, supplier payment checks/allocation, stock adjustment and product edit movements.
- Customer directory, sale RBAC grant/deny, password hash upgrade, user management guards, logical backup/restore.
- No destructive migration. Existing package and DB name preserved. Version bump only. Added host and Dart tests and local verification script.
- Limitations: see REMAINING_ISSUES. No APK, no compiled Flutter verification.

## 1.1.0 baseline
Dynamic identity, presets, additive V5 invoice snapshots, legacy screens and improved sale checks retained as basis. Original V1 docs replaced/extended to reflect V2; original source archives remain unchanged outside deliverable.
