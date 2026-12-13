# V9 current status — source release candidate; NOT production approved
No dependency changes; exact inherited lockfile. V8 verification logs not available; operator reported successful build.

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

# V7 dependency baseline
Exact verified V6 pubspec.lock retained; only application version changes in pubspec.yaml. No new packages. `sqlite3 2.9.4` / `sqflite_common_ffi 2.3.5` remain pinned. Verification script still checks compatible resolved dependencies.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5.0.0 — verified baseline and current evidence

Operator evidence dated 2026-12-13 01:50:33 (V4.1.1 only): report and archive `verification.txt` byte-identical; archive integrity passed; 9 entries. Flutter 3.47.2 / Dart 3.13.2; Android SDK 36.1.0; Java 21; Gradle 8.14.0, AGP 8.11.1, Kotlin 2.2.20. Pub get, strict analyze (No issues found), Flutter tests (25/25), debug APK all exit 0. Doctor reports Windows C++ workload absent; APK build logs warn of future Gradle/AGP/Kotlin support and Java source/target 8. The actual resolved `pubspec.lock` is imported byte-for-byte, including FFI 2.3.5, sqlite3 2.9.4; no dependency declarations or Android/iOS configuration changed except app version in pubspec. These are not V5 execution results.

Evidence SHA256:
- supplied transcript: `f9778633cce3cf5f52a5189eb4f8c44793a9f784b18184be43f866fe0b08080c`
- supplied log ZIP: `bb7628429ae05b72a86dcbbf821466d05ba3f30a334b2654005caa3173169084`
- adopted resolved lock: `43cbb89526d501465fc4a86028575f487d4344bca8016d2a7037f817b4413e2b`


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — Targeted test dependency correction

Root cause: `sqflite_common_ffi: ^2.3.3` resolved to 2.3.5 with sqlite3 3.9.3; the older Windows loader uses the removed `package:sqlite3/open.dart`. The upstream FFI changelog documents that earlier 2.3.x releases permitted sqlite3 <4, whereas 2.4.x uses sqlite3 3.x and build hooks.

Only dev_dependencies changed: exact `sqflite_common_ffi: 2.3.5` and `sqlite3: 2.9.4`. This keeps the FFI version used in the operator run and chooses the upstream-supported v2 API family. The FFI 2.3.5 docs describe a bundled Windows debug SQLite DLL. No new Android application dependencies, no dependency overrides, no global upgrade, no cache deletion and no changes to production SQLite driver or application DB. No change to Android, iOS, Gradle, AGP or Kotlin files. The inherited pubspec.lock is retained as a baseline because pub get cannot be executed here; it is NOT a resolved V4.1.1 lockfile. Local `flutter pub get` must regenerate it; the verifier records the exact resolved lockfile, hash and versions and fails if pins are not honored.

Upstream references: https://pub.dev/packages/sqflite_common_ffi/changelog (2.3.7+1, 2.4.0+3); https://pub.dev/packages/sqflite_common_ffi/versions/2.3.5 (Windows debug setup); https://pub.dev/packages/sqlite3/versions/2.9.4. Compatibility decision is source/documentation based; actual pub resolution, Windows native loading and Android rebuild are unverified.

---

## Historical V4.1.0 record — superseded where applicable

# Dependency compatibility — V4.1

No dependency constraint changed. pubspec.lock retained byte-for-byte from V4.0.0. Only pubspec application version changed. Retain Flutter 3.47.2 / Dart 3.13.2 as operator-reported successful V3 baseline, not independently validated for V4/V4.1. `flutter pub get` required for local lock resolution. No `flutter pub upgrade`.

- sqflite ^2.3.0, sqflite_common_ffi ^2.3.3 dev: real repository integration tests use existing package.
- crypto ^3.0.3, cryptography ^2.7.0, flutter_secure_storage ^9.0.0: existing backup/security packages; no cryptographic library replacement; FFI tests mock secure storage, not production Android keystore.
- provider ^6.1.1, file_picker ^8.3.7, printing/pdf, local Cairo fonts: retained. No new online runtime service.
- Flutter lints ^3.0.1 retained. Modern `initialValue` and `WidgetStatePropertyAll` assume reported Flutter generation. Review any actual dependency resolution warnings after local build; no evidence supports mass upgrade.
