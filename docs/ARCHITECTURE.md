# V9 current status — source release candidate; NOT production approved
Existing Provider/SQLite retained. New presentation-only ReceiptPresentation, receipt schema and PDF preview are integrated into existing sale transaction and backup service; no parallel finance engines. Shared RetailStatus and bounded form/list applied in existing screens. No broad architecture rewrite.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 integration
POS -> SaleRepository.postSale -> CreditRepository.validateNew/open (existing SQLite transaction) -> existing sales, payments, inventory, customer_debts, journals. CustomerCreditScreen -> postLimit/postCollection -> receipt + actual tender + journal + aggregate update atomically. RefundRepository.postRefund -> allocateRefund -> same return/stock/journal path. ReportRepository uses actual balanceSql/reportSql, StoreProfile handles new visible metric and receipt footer. Existing Provider, repositories, migration and security pattern retained. No duplicate ledger or stock engine. Full architecture refactor remains incomplete.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 integration architecture

Existing Provider + SQLite preserved. Checkout dialog calculates from `InvoiceRules` pure domain; repository recalculates independently. `SaleRepository.createSale` -> database transaction -> `postSale` (shared by actual Dart tests) -> stock and FEFO, existing payment rows, `JournalRules.settlement` and `JournalRepository.post`, audit and held-cart deletion. `RefundRepository.refund` -> transaction -> `postRefund`; uses original line/tender snapshots and cumulative allocations. `InventoryCountRepository.post` -> `postCount` -> actual stock adjustment plus journal. `ReportRepository` and `SaleRepository` queries remain read models. No second ledger or inventory. `StoreProfile` and Provider carry persisted menu settings. This is targeted integration, not a full architecture rewrite or universal dependency injection. See matrix and finance policy.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

V9 extends the existing Feature-First retail data layer with PurchaseReturnRepository and existing JournalRepository, SupplierRepository, RetailRepository and backup services. Purchase detail calls return service; all effects share a SQLite transaction. No duplicate inventory store. Theme settings remain StoreProfile/Provider. No full legacy refactor.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: ترحيل JournalRepository داخل معاملات المستودعات القائمة؛ BatchRepository يجزئ products.quantity مع تخصيص FEFO ولا يضيف مخزونًا مستقلاً. Feature-first امتداد تدريجي، لا توحيد كل الوحدات. انظر FINAL_REQUIREMENTS_MATRIX.md.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7 يدمج الحقول مع ProductRepository، السلال مع SaleRepository، الجرد مع جداول الجرد القديمة، والمطابقة مع المصادر الحالية. ليست إعادة هندسة كاملة. مخطط V7 في closure_schema.dart. جلسة محلية 24h، LoginThrottle مشترك للخدمتين، النسخ المشفرة في BackupCipher.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Architecture — V2.0.0

## Boundaries
Keep legacy Flutter modules: manager, worker, shared, core/database/auth/store/theme. New feature-first module `lib/features/retail` uses domain (RetailRules), data (schema, repositories, backup, refunds), presentation (settings, product, refund, backup, customer screens). Provider remains identity state; existing stateful screens continue to own local view state. No framework or engine replacement.

## Flow
- Manager settings → RetailCenterScreen → RetailRepository → SQLite transaction → audit_logs. StoreProvider reloads after selecting a dynamic activity.
- Product menu → RetailProductScreen → field values/variant creation/unit mappings/stock adjustment; legacy product list reloads. A variant is a separate products row with an FK mapping to its parent; all existing POS and purchase queries naturally use its own stock and prices.
- Worker POS / purchase form → product unit mapping → RetailRules exact decimal conversion → integer quantity in stock unit → original repositories. Conversion is UI normalization, not a different stock ledger.
- SaleRepository validates actor and permission, computes cents, writes sales, sale_items, retail_money_sales/items, movements, payments and cashbox/wallet entries in one transaction. Legacy REAL amounts remain for existing screens. RefundRepository handles supported invoices atomically and stores links to individual sale_items.
- PurchaseRepository posts new orders on receive, with marker retail_money_purchases; new cash purchases debit cashbox, credit purchases create supplier debt. Old orders retain old posting behavior. Supplier payment allocation handles V6 obligations FIFO.
- Backup repository captures SQLite tables and managed store_brand PNGs; checksum envelope, schema validation, safety snapshot, transactional row replacement, FK/integrity checks and session clear at UI level.
- Authentication: legacy two facade classes preserved; common PBKDF2 implementation; legacy SHA-256 verifies and upgrades on successful login. User repository manager guards and sale grant/deny at transaction boundary.

## Known design boundaries
This is selective feature-first extraction, not a full rewrite of all old modules. Legacy reports, direct database access, and old sync/attendance/expenses/cashbox services remain. No cloud dependency added. Android/iOS folders preserved; only Android/iOS source targets are present. New screens primarily Arabic, no exhaustive RTL/LTR or responsive validation. See REMAINING_ISSUES.
