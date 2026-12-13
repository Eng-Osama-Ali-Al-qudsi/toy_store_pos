# V9 current status — source release candidate; NOT production approved
V11 logical snapshot format universal-retail-v11; earlier schema adapted with NULL receipt fields. Managed logo references remapped on restore, missing asset omitted. Encryption unchanged. Verify old and new backups, real device file plugin and financial reconciliation on test copy before migration. No automatic downgrade.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7.0.1 verification scope
No change to the V10 schema, repository code, or financial/inventory/backup test sources. V7.0.0 operator suite had 43 passes and a sole receipt-widget failure, including successful V10 backup test. V7.0.1 host checks passed; Flutter rerun, Android migration and device restoration remain pending. See VERIFIED_V700_BASELINE.md.

---

## Historical record — superseded where applicable

# V7 / V10
DatabaseHelper retains original pre-upgrade checkpoint + file copy (plaintext physical backup, protect it). No destructive migration. Logical encrypted backup version 10 adds four tables; V6–V9 logical adapters append empty V10 tables and preserve old values, do not synthesize debt journals. V10 restore uses existing transactional replacement with FK/integrity and credit reconciliation before commit; V10 backup cannot be restored in a V9 target. Actual encrypted roundtrip test written, not run. For a real store, export encrypted V6 backup and preserve matching APK/signing and DB copy before upgrading a test device; never use a V10 DB with older APK. Managed assets limited to existing PNG scope.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 — remaining commercial blockers

- Customer credit and collection, mixed tenders beyond one cash/one wallet, deposits, partial outstanding payment, paid purchase refunds, comprehensive vouchers and shift close remain incomplete. No new independent engine was created.
- Historical REAL migration, balanced opening balances, editable chart of accounts, complete general ledger/statutory trial balance/income statement, FX and multi-currency reconciliation remain incomplete. Exact minor-unit sale calculations do not make legacy REAL balances precise.
- Serial numbers/warranties, per-lot count, product bulk import/export and advanced filters, complete inventory valuation/accounting of all movements and fractional base-unit model remain incomplete. Existing FEFO and integer base conversions retained.
- Dynamic setup/currency/tender policy/module toggles/shortcut and dashboard layout customization, full invoice/print designer, full bilingual visual redesign, accessibility and tablet testing not complete. Existing custom business supports fabrics/wholesale through custom activity; no all-business E2E evidence.
- Whole-system RBAC, audit and backup/restore on real Android, performance and actual device security validation remain open. Existing encrypted backup service unchanged. No new real Android run. Validate rollback using synthetic clone; never uninstall current app or replace production DB to test.
- No claim of commercial readiness: V5 Flutter analyze/test/build and every business E2E are pending. No APK included. The prior V4.1.1 baseline passes do not transfer to V5.

Existing backup format V9 unchanged; copied prior test files intact. Use independent clone for upgrade and test restoration.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

V9 additive migration; original app/database identifiers unchanged. Encrypted logical snapshots support V9 and older V6–V8 adapters. Version validation and failed restore PNG cleanup added. Physical pre-upgrade snapshot remains unencrypted; protect it. Actual Dart restore tests written but not run. Never downgrade V9 in place; restore original backup with original app version in a separate environment.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V8 إضافي، نسخ V8 مشفرة بالصيغة URP7 نفسها، مواءمة V6/V7 منطقيًا دون اختلاق بيانات. مطابقة رصيد الدفعات وتخصيص المرتجعات قبل commit. نسخة الترقية الفيزيائية غير مشفرة؛ لا تشغيل Android. راجع DATABASE_MIGRATION_VALIDATION.md.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7 إضافي؛ يحتفظ بنسخة DB الفيزيائية السابقة للترقية كما في V6، وهي غير مشفرة. نسخة منطقية مشفرة V7 وكلمة مرور 12–256 حرف؛ V6 plaintext مدعوم بالمواءمة الإضافية عند الاستعادة، لا تعديل المصدر. نسخة الأمان قبل الاستعادة مشفرة بكلمة المرور المدخلة. لا تحذف التطبيق؛ احفظ الأرشيف والمفتاح الأصلي. لا استعادة Android مختبرة؛ لا تشمل الصور الخارجية أو تفضيلات الجهاز. راجع REMAINING_ISSUES.md.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Migration and Backup

1. Keep original ZIP, signing key and application untouched. Export existing database and managed app assets before any install; V4/V5 app had limited backup. Do not uninstall. APK must match original signature for upgrade.
2. V6 `onConfigure` retains V1 pre-upgrade WAL checkpoint and timestamped `.bak` copy. V4→V5 applies additive migration; V5→V6 creates tables, indexes, triggers and seeds; both run via sqflite upgrade transaction. SQLite host tests verified exact DDL against synthetic V4 fixture and preserved all original rows. Device onConfigure/checkpoint and actual sqflite migration were not run.
3. New backup screen saves a portable `.retailbackup` JSON envelope with SHA256, version 6, column list, all current table rows, sequences, managed `store_brand` PNG files. 80 MB envelope / 30 MB assets limit. Other external images, shared preferences/theme/language, secure storage, Android signing keys not included. File is plaintext; keep private. Export platform picker not device-tested.
4. Restore only V6 with exactly matching schema. Inspect counts, require typing استعادة; repository writes timestamped safety copy in private `retail_safety`, stages managed files under new random names, then replaces table rows in one transaction with deferred FK checks and integrity_check. Database schema and file are not dropped. Invalid transaction rolls back. Staged orphan assets may remain on failure; old images not deleted. Successful UI logs out and reloads identity; use restored manager credentials. Restore asset path remapping only for managed store_brand files; missing logo falls back.
5. If a device migration fails, do not attempt uninstall/destructive downgrade. Keep `.bak`, use a verified copy with same signing key and appropriate original schema on a test device. Manual recovery from `.bak` needs developer-controlled offline restoration; no raw database overwrite UI.
