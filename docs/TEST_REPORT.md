# V9 current status — source release candidate; NOT production approved
V8 Flutter success (49/49, strict analyze, debug APK) is operator-reported in the current order. The referenced V8 verification logs were not available in the current environment; no independent Flutter log verification claimed. V8 source manifest independently verified 302/302. V9: 69/69 Python/SQLite host checks passed; 49 prior Dart cases retained byte-for-byte, 5 new cases written, expected total 54; no Flutter/Dart/Android SDK or PowerShell available here. No V9 APK, analyzer result or device runtime claim.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7.0.1 — current verification
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.
See VERIFIED_V700_BASELINE.md and STABILIZATION_V701.md. 44 declared tests preserved; 43 tests other than the repaired widget test are unchanged. The lockfile, analyzer rules and native config are byte-identical to V7.0.0. No SDK upgrade, no APK.

---

## Historical record — superseded where applicable

# V7 results
Python/SQLite 63 passed, 0 failed. Tests exercise SQL/fixture/source checks, not Dart service execution. New test files v7_credit_integration_test.dart (6) and v7_receipt_widget_test.dart (1). Total 44 expected with 37 preserved. Not run Flutter analyze/test/build, Android tests, visual/device integration. No runtime verification of V7.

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

# V4.1.1 — Executed vs pending

52/52 host Python/SQLite checks pass; see HOST_TEST_LOG.txt. 25 declared Dart tests retained/added, unexecuted on V4.1.1. V4.1.0 operator analysis failed (161 issues), tests failed to load affected suites due to incompatible FFI dependency, debug APK built successfully. No new Flutter analyzer, pub get, Dart formatting, test run, APK build, Android upgrade or printer result. See VERIFIED_BASELINE.md, REGRESSION_TEST_REPORT.md and FLUTTER_ANALYSIS_REMEDIATION.md. No new production readiness assertion.

---

## Historical V4.1.0 record — superseded where applicable

# V4.1.0 — current update

Executed 49/49 host Python/SQLite checks; see HOST_TEST_LOG.txt and REGRESSION_TEST_REPORT.md. 8 new Dart tests written, not run. No valid V4 transcript; V3 user exit-code evidence only. No APK, analyzer or Flutter result for V4.1.

---

## Historical baseline — V4 and earlier (not current status)

# V4.0.0 — تقرير الاختبارات الفعلي

- `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` : 42/42 passed (31 inherited + 11 V8), 0.643s, Python 3.13.5 / SQLite 3.46.1. Actual V8 DDL, constraints and report queries; inherited reference simulations and source wiring are not Dart runtime tests. Full output: HOST_TEST_LOG.txt. Some fixture connections emit ResourceWarning; no test failure.
- `test/v8_integration_test.dart`: four tests invoking actual Dart services with sqflite_common_ffi, including journal posting, batch operations, expired stock rejection and variant combinations. Written, NOT RUN. Updated store profile tests also NOT RUN.
- Flutter SDK, Dart and Android SDK absent. No pub get, format, analyze, Flutter tests, Android integration, PowerShell execution or APK build. No device build log supplied. Lockfile retained from V3; resolve with flutter pub get. Do not treat a written test as passed.
- Execute `VERIFY_AND_BUILD.ps1 -Format` locally, then acceptance scenarios on a clean install and a disposable copy of historical data. No production approval. See FINAL_REQUIREMENTS_MATRIX.md.

---

## السجل التاريخي السابق — ليس حالة V4

# تحديث V3.0.0 — الحالة الحالية

V7: 31/31 اختبار Python وSQLite (19 موروثة + 12 جديدة). SQL DDL فعلي، واستعلامات مطابقة فعلية، ومحاكاة معاملات وجرد وسلال واستعادة، ومرجع Python للتشفير، وفحص ربط المصدر. لا تشغيل Dart أو sqflite/Flutter/Android. أضيف اختباران Dart للتشفير لم يشغلا. تحذيرات ResourceWarning من اتصالات SQLite الاختبارية غير المغلقة في بعض الاختبارات الموروثة/الجديدة؛ لا نتائج تطبيقية. HOST_TEST_LOG.txt يحتوي السجل الحقيقي. Python 3.13 وSQLite المحلي؛ Flutter/Dart/SDK غير متاح. لا أخطاء بناء مرفقة من المستخدم.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Test report — executed vs pending

## Actual execution
`python tools/verify_source.py`: 7/7 passed (baseline exact V5 SQL, original data fixture, duplicate invoice rollback, source import paths, identifiers).
`python tools/verify_v6.py`: 12/12 passed (V4→V5→V6 DDL, empty schema, switching activities and keeping field values, variant independence and nesting/duplicate rejection, compatible unit mapping, refund over-quantity and rollback, integer snapshots, purchase marker and rollback, explicit permission grant/deny, logical restoration simulation, PBKDF2 Python reference vector, source wiring).
These are host SQLite and Python reference/simulation tests, not execution of production Dart repositories. `HOST_TEST_LOG.txt` includes actual command outputs and environment.

## Written but not executed
`test/retail_rules_test.dart`: five Dart tests (money, unit conversion, typed validation, legacy/password reference and salted password verification). Existing V1 widget/profile tests preserved. Flutter SDK, Dart, ADB and Android SDK are not installed here; no `flutter pub get`, formatting, analyze, test, integration tests or APK build performed. No actual physical device, signing or printer tests. PowerShell script provided but PowerShell is absent here. The test names do not imply Dart passed.

## Local release gate
Run VERIFY_AND_BUILD.ps1 -Format. Fix any analyzer/build failures; run synthetic end-to-end tests on clean install and upgrade copy: grocery (250g, carton purchase), shoe variants (two SKUs), bags/toys, custom activity, field errors, manager/worker sale deny, purchase cash/credit, repayment, partial/full refund and insufficient balance, duplicate tap, restore corrupt/valid backup, password upgrade, restart offline, RTL/LTR, small screen, accessibility, reports and printing. Compare database counts/ledger before/after. Never test first on real shop database. No release sign-off until completion.
