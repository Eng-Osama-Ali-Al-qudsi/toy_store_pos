# V9.1.1 — Actual regression evidence

V9.1.0 supplied transcript: strict analysis 34 issues (26/2/6); +44 -7 events; V9 presentation 5/5; debug APK failed. V9.1.1: 75/75 host tests passed, including both lexical regression checks; 150 Dart files scanned. All 58 old Flutter cases retained (V6 display test strengthened), 1 added; 59 expected. Flutter SDK/Android SDK absent: official format, strict analysis, all 59 tests, APK and runtime not run. Inherited Python ResourceWarnings remain. See STABILIZATION_V911.md and HOST_TEST_LOG.txt.

---

## Historical record (not current verification evidence)

# V9.1.0 — اختبارات عدم التراجع

73/73 host tests passed (69 inherited + 4 new); see HOST_TEST_LOG.txt. New host tests execute actual UserRepository.activitySql over two users and 2 shifts; test existing permission/session table fixtures and FK, check PNG/XML resources, and source wiring. They do not execute Dart. Four new Flutter tests in test/v91_experience_test.dart: safe null scaling and extreme palettes; rendered chip label contrast; actual repository attendance 4+5h duplicate/cross-user denial; actual worker credit sale and collection, balance, audit, stock, rejection and retry. 54 previous Flutter tests unchanged (expected count from V9, no V9 execution logs supplied); 58 expected total. No Flutter execution here. Inherited host ResourceWarnings for unclosed SQLite connections may appear; no failures. VERIFY_AND_BUILD.ps1 checks V9.1.0+14 and targets new tests, strict analyzer, full suite and build. No lint suppression.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
V8 Flutter success (49/49, strict analyze, debug APK) is operator-reported in the current order. The referenced V8 verification logs were not available in the current environment; no independent Flutter log verification claimed. V8 source manifest independently verified 302/302. V9: 69/69 Python/SQLite host checks passed; 49 prior Dart cases retained byte-for-byte, 5 new cases written, expected total 54; no Flutter/Dart/Android SDK or PowerShell available here. No V9 APK, analyzer result or device runtime claim.

`test/v9_presentation_test.dart`: five new cases (contrast, receipt settings, secure draft, responsive status/form, V11 sale+backup). All 49 inherited Dart cases byte-identical. `tools/verify_release_v900.py`: three actual host checks (DDL preservation incl credit rows, snapshot rollback, source wiring). All 69 host checks executed; see HOST_TEST_LOG.txt. Older host version guards extended to V9 without skipping business assertions.

---
## Historical record (superseded where applicable)

# V8 regression
66/66 host checks actually passed. 44 prior Dart cases preserved; exact operator fix imported; five new Dart cases written. No Flutter analyzer/test/build/Gradle/Android run here. Two inherited Python version allowlists extended for exact V8 version; no test removed or business assertion weakened.

---
## Historical record (superseded where applicable)

# V7.0.1 — current verification
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.
See VERIFIED_V700_BASELINE.md and STABILIZATION_V701.md. 44 declared tests preserved; 43 tests other than the repaired widget test are unchanged. The lockfile, analyzer rules and native config are byte-identical to V7.0.0. No SDK upgrade, no APK.

---

## Historical record — superseded where applicable

# V7 regression
63/63 actual Python/SQLite host tests pass (58 inherited + 5 new). Two inherited host assertions were adapted to accept V7 version and use V10 schema for new reconciliation SQL; no test skipped. All 37 inherited Flutter test sources identical. Seven additional Dart/Widget tests written, total 44 expected, NOT RUN. No APK. Actual prior V6 log success in VERIFIED_V600_BASELINE.md; current host log in HOST_TEST_LOG.txt.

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

# V4.1.1 — Regression results

Host command: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v`. 52/52 passed (49 inherited + 3 new). New host tests execute literal fixture INSERT statements extracted from the actual v8 and v9 Dart integration tests against their corresponding actual DDL, check FK/integrity and table counts, and check exact test pins / strict verification flags. No substitute Python business logic introduced. Historical host tests include reference simulations; some emit inherited ResourceWarning for unclosed fixture connections. See HOST_TEST_LOG.txt. No production DB or financial fixture data touched.

Operator V4.1.0: 13 tests reported passed, 3 loading/compiler failures; not a confirmed accounting or inventory assertion failure. V4.1.1 retains all 24 prior declared Dart tests and adds one targeted worker settings RadioGroup widget regression (25 declared total). Existing test assertions unchanged; only const in profile fixture. FFI integration tests, backup test and new widget test have not been rerun in Flutter. No financial/migration changes justified by the supplied compiler failure. Verify again on Windows; further runtime failures may only be visible after compilation works.

---

## Historical V4.1.0 record — superseded where applicable

# Regression testing V4.1

Actual host command: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v`. 49/49 passed, including all 42 inherited checks and 7 V9 checks. Initial run exposed one outdated test assumption: V7 expected exactly 12 reconciliation SQL statements; V9 adds two. V7 test now explicitly scopes old-schema checks, V9 tests execute both new queries against V9. No assertion disabled. Inherited Python tests emit ResourceWarning for unclosed SQLite connections; these are not Flutter analyzer issues. See full HOST_TEST_LOG.txt.

Host checks execute actual DDL/report SQL, schema preservation, FK/unique/quantity/rollback, backup table roundtrip, exact prospective activity/account query and new reconciliation; some historical checks are simulations/source wiring. Not proof of execution of Dart or app.

`test/v9_integration_test.dart`: 7 new tests using production repository methods with sqflite FFI and mock SecureStorage (credit note/idempotency, authorization/mismatch, exact original lot, bulk prices & barcodes, supplier edit protection, backup V8 adapter & unsupported version, encrypted restore/invalid FK rollback/managed logo). `test/store_profile_test.dart`: one added profile persistence test. All 8 new Dart tests **written, not executed**. V8's 4 tests plus all older Dart tests retained. Existing backup_cipher_test preserved. No local analyze or Flutter build. V3 user logs show test exit 0, not count of passed tests directly. No usable V4 logs. Run `VERIFY_AND_BUILD.ps1` and review real outputs before claiming any Flutter pass or production readiness.
