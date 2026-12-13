# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 source and evidence
New authorization/limit/overpayment and rollback tests call actual services; not run. Host DDL/source checks pass. Prior V6 actual encrypted restore tests passed for V9; V10 restore actual Dart test pending. See RBAC_COVERAGE_MATRIX.md.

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

Authorization actual-service test written; Android security and backup verification still pending.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — Security regression scope

No security policy, password algorithm, permissions or backup cryptography changed. Guarded the existing password-change UI when disposed and corrected braces in backup capture without changing scope. Actual Dart security/backup tests pending because prior FFI compilation failure prevented full execution. No new security approval.

---

## Historical V4.1.0 record — superseded where applicable

# V4.1.0 — current update

Actual Dart tests written for unauthorized return, encrypted backup wrong password/tamper/version/failed restore and managed logo; not executed. Host constraints passed. No device security approval.

---

## Historical baseline — V4 and earlier (not current status)

# التحقق الأمني V4

- حراسة إدارة المحافظ داخل المعاملة (manageWallets) وتثبيت الرصيد الحالي والافتتاحي عند تحديث بيانات المحفظة. حراسة قراءات مبيعات المدير العامة، مبيعات المستخدم نفسه، تفاصيل الفاتورة عبر SaleRepository، وحذف بيانات التكلفة/الربح في تفاصيل الفاتورة عندما لا توجد صلاحية viewPurchasePrice.
- حراسة المدير لتمكين الدفعات وإتلافها وقراءة دفتر الحركات. UUID ثابت في POS؛ التحقق من البائع والفاتورة والمحتوى والدفع والقيد عند إعادة الطلب. لا idempotency شامل لكل الخدمات.
- موروث V3: PBKDF2، جلسة محدودة، حد محاولات، AES-GCM وPBKDF2 للنسخ. لم ينفذ Flutter encrypt/decrypt هنا. الاختبار المرجعي Python ليس اعتماد تنفيذ Dart.
- SQLite محلي غير مشفر؛ صلاحيات القراءة لبقية الخدمات غير مكتملة؛ POS لا يزال يحمل بعض بيانات المنتجات/المحافظ الموروثة؛ لا حماية ضد جهاز مخترق أو تغيير الوقت أو ملفات نسخة فيزيائية غير مشفرة. لا اختبار penetration أو تدقيق مستقل.
- لا كلمات مرور تشغيل حقيقية أو مفاتيح توقيع جديدة مضافة. ملفات بيانات الاختبار اصطناعية. لا ادعاء اجتياز RBAC شامل. راجع TEST_REPORT.md.
