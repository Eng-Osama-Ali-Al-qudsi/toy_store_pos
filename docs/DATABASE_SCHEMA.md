# V9 current status — source release candidate; NOT production approved
V11: 59 existing tables, four nullable TEXT columns added only to sales: receipt_footer_snapshot, receipt_terms_snapshot, receipt_template_snapshot, receipt_logo_snapshot. Schema source lib/core/store/receipt_schema.dart. No data conversion or backfill. Historical columns NULL. `toy_store.db` and `com.toystore.toy_store_pos` unchanged. Backup supports V11 with V6–V10 adaptation; actual Flutter restore not run.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V10 additive schema (V7 app)
59 tables after migration (55 prior + 4 new). No historical rows changed. retail_credit_limits (customer PK, integer cap); retail_credit_terms (existing debt PK, unique sale, exact initial debt/cash/wallet, currency, due date); retail_credit_receipts (unique request/payment, actor, exact amount); retail_credit_refund_allocations (return + account PK, debt FK, exact amount). Two indexes and three guards on term source, receipt source, return cap. DDL is in `lib/features/retail/data/credit_schema.dart` and `schema_v10_additions.sql`. Both fresh create and upgrade call it. Old `customer_debts` and `sales` tables retained. No destructive SQL.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 integration architecture

Existing Provider + SQLite preserved. Checkout dialog calculates from `InvoiceRules` pure domain; repository recalculates independently. `SaleRepository.createSale` -> database transaction -> `postSale` (shared by actual Dart tests) -> stock and FEFO, existing payment rows, `JournalRules.settlement` and `JournalRepository.post`, audit and held-cart deletion. `RefundRepository.refund` -> transaction -> `postRefund`; uses original line/tender snapshots and cumulative allocations. `InventoryCountRepository.post` -> `postCount` -> actual stock adjustment plus journal. `ReportRepository` and `SaleRepository` queries remain read models. No second ledger or inventory. `StoreProfile` and Provider carry persisted menu settings. This is targeted integration, not a full architecture rewrite or universal dependency injection. See matrix and finance policy.

V9 schema unchanged (55 tables). No migration step, DDL or historical REAL conversion.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

V9 adds retail_purchase_returns (id, request_id unique, purchase_item_id FK, quantity, amount_minor, currency, actor_id FK, reason, created_at); index by purchase_item_id and quantity limit trigger. 55 tables. V8 and earlier data preserved.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V8: 54 جدولًا؛ سبعة إضافية وعمود اختياري وفهرسان وثلاثة triggers. راجع schema_v8_additions.sql وDATABASE_MIGRATION_VALIDATION.md. لا إعادة كتابة REAL.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7: 47 جدولًا؛ إضافتان retail_field_history وretail_held_carts؛ counted وmovement_checkpoint في inventory_count_items، أربعة فهارس جديدة. لا تعديل لقيم REAL أو الجداول القديمة. migration من V4/V5/V6 في DatabaseHelper؛ schema_v7_additions.sql. مخطط V6 السابق أدناه مرجع تاريخي.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Database schema V6

Database name `toy_store.db`; current `user_version=6`. V4 schema in `schema_v4.sql`, V5 additive columns in `lib/core/store/store_schema.dart`, V6 DDL in `lib/features/retail/data/retail_schema.dart` (mirrored in `schema_v6_additions.sql`). V6 seeds 12 business labels and 11 unit labels; the Dart migration maps the legacy active business into the dynamic registry without changing prior rows. `onCreate` runs both additive stages. No original columns or tables dropped. V4 fixture contains 33 original tables. V6 adds 12 tables (45 total), 3 explicit indexes and 3 triggers; `sqlite_sequence` is SQLite internal and excluded.

| Table | Purpose and linkage |
|---|---|
| retail_businesses | unlimited activity names; active marker |
| retail_fields | typed definitions; optional activity/category FKs, options JSON, required/active, position, regex |
| retail_field_values | product + field composite PK, current stored text and timestamp |
| retail_variants | product PK, parent product FK, attributes, uniqueness and nonnested trigger |
| retail_units | unit names and compatibility dimension |
| retail_product_units | product/unit, integer rational conversion |
| retail_product_base | one base unit per product; fixed after set by repository |
| retail_money_purchases | purchase FK, integer total/currency, posted marker |
| retail_money_sales | sale FK, integer total, scale=2, currency |
| retail_money_items | sale_item FK, integer price/cost/total |
| retail_refunds | return FK, request idempotency key, integer refund/currency |
| retail_refund_lines | return and original sale_item link, quantity and amount; prevents over-return |

Legacy tables, constraints, IDs and REAL columns retained. Existing user_permissions is reused. No bulk minor-unit conversion/backfill: older transactions may have a different precision or inconsistent ledger, so no invented rounding or historical currency. Current field values are overwritten on explicit edit; disabled definitions retain values; no versioned field history yet. SQL constraints are complemented by Dart validation; they are not equivalent to a full database security boundary.
