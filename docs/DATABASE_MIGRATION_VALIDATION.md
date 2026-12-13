# V9 current status — source release candidate; NOT production approved
Actual host DDL V10->V11 executed on fixtures containing financial and credit records; compared all rows including sales original columns, verified NULL additions and foreign_key_check, integrity_check on fixture. Production migration and Android encrypted backup/restore remain unverified. No production DB accessed. Physical pre-upgrade copy and verified encrypted logical backup recommended; rollback requires matching old app and verified pre-upgrade copy, not in-place downgrade.

---
## Historical record (superseded where applicable)

# V7.0.1 verification scope
No change to the V10 schema, repository code, or financial/inventory/backup test sources. V7.0.0 operator suite had 43 passes and a sole receipt-widget failure, including successful V10 backup test. V7.0.1 host checks passed; Flutter rerun, Android migration and device restoration remain pending. See VERIFIED_V700_BASELINE.md.

---

## Historical record — superseded where applicable

# V10 host migration verification
Host test `verify_release_v700.py` executes literal new DDL on previous V9 synthetic fixture, sets user_version=10, verifies snapshot equality of every original table and original rows, foreign_key_check and integrity_check. 59 tables. Real-device onUpgrade/physical backup and old live DB not exercised. Previous schema migration files unchanged. Failed V10 onUpgrade must abort; restore original matching backup rather than opening V10 in V6.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5.0.0 — validation result

- Host Python 3.13.5 / SQLite 3.46.1: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` → 55/55 PASS, including all 52 inherited host checks; see `HOST_TEST_LOG.txt`. Inherited tests emit ResourceWarning for unclosed synthetic DB handles; no failures. 3 new tests run SQL literally extracted from actual Dart repositories against synthetic rows: sales totals and profit excluding refunded tax, two-tender listing without duplication, prospective journal period tax and stock adjustment. These tests do not execute Dart transaction code.
- All seven inherited Dart test files (25 test cases) byte-identical to V4.1.1. Six new tests in `test/v5_checkout_integration_test.dart` execute domain rules, production `SaleRepository.postSale` and `RefundRepository.postRefund` in FFI transactions, refund rollback, authorization/oversell rollback, production inventory count posting, and stored menu order. 31 total cases expected; none run for V5 in this environment. Do not equate code-written with passed.
- Flutter/Dart/Android SDK/PowerShell unavailable here. V5 analyze, format, test, APK, integration on actual Android, UI acceptance, performance and signing not run. Run `VERIFY_AND_BUILD.ps1` locally. Previous V4.1.1 success is operator evidence only.
- No existing file removed; inherited schema and migration files, DB helper, all prior tests, analyzer config, Android/iOS files byte-identical. No new schema/table or conversion. Version 5.0.0+8, DB 9, 55 tables, application ID and DB name unchanged.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — Database V9 preserved

No new migration. DatabaseHelper, constants, schema Dart files and SQL migration documentation are byte-for-byte unchanged. 52 host checks passed including historical migration fixtures and direct SQL from v8/v9 Dart test setup; Android migration and real shop data are not tested. No historical REAL rewriting or ledger change.

---

## Historical V4.1.0 record — superseded where applicable

# V4.1.0 — current update

V8→V9 adds one table, one index and one trigger; exact SQL in schema_v9_additions.sql. Host preservation/constraint tests passed, no conversion of historical financial values, no actual Android migration.

---

## Historical baseline — V4 and earlier (not current status)

# تحقق الترحيل V4 → V5 → V6 → V7 → V8

`DatabaseHelper` يطبق SQL إضافيًا عند إنشاء قاعدة جديدة أو ترقية قديمة. V8 يضيف سبعة جداول (journals, journal_pairs, batch_products, purchase_batch_info, batches, batch_sales, batch_returns)، وعمود cost_total_minor اختياري في retail_money_items، وفهرسين وثلاثة triggers. لا حذف أو تغيير لقيمة قديمة. يحتفظ باسم toy_store.db ومعرّف الحزمة الأصلي. نسخة SQLite الفيزيائية السابقة للترقية تبقى غير مشفرة داخل مساحة التطبيق، وهذا خطر معروف؛ لا تحذفها تلقائيًا.

اختبار actual DDL على SQLite: استنساخ fixture V4، تطبيق V5–V7، إضافة لقطة نقدية V7، حفظ جميع الأعمدة والقيم قبل V8، تنفيذ DDL V8 ثم المقارنة لكل جدول/عمود. PASS؛ 47→54 جدولًا، cost_total_minor للقديم NULL، foreign_key_check فارغ، integrity_check=ok. اختبار إنشاء schema فارغ عبر نفس DDL PASS، وليس تشغيل onCreate عبر sqflite. لا اختبارات لبيانات حقيقية ولا تنفيذ ترقية Flutter.

النسخ المنطقية V6/V7 تُطابق بإضافة الجداول الفارغة والعمود NULL، دون قيد تاريخي تلقائي. V8 encrypted envelope يحافظ على تنسيق URP7 cryptographic header، مع payload version=8. الاستعادة تفحص FK وintegrity وتطابق مجموع الدفعات والمرتجعات؛ Android pending. النسخ لا تحول REAL؛ لا فروق تقريب مصطنعة. راجع schema_v8_additions.sql وtools/verify_v8.py.
