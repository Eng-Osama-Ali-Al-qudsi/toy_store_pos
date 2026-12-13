# V9 current status — source release candidate; NOT production approved
Native toolchain, lockfile and analyzer options unchanged. No Flutter/Dart/Android SDK/PowerShell in host. V9 verification script includes focused new tests, full strict analyzer and APK gate.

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

# V7 toolchain
Preserved the verified V6 resolved lock, Flutter analyzer options and all native Android/iOS build files. Flutter 3.47.2/Dart 3.13.2/Java 21/Gradle 8.14.0/AGP 8.11.1/Kotlin 2.2.20 on user's device. No SDK in host, no V7 build performed. Previous platform deprecation warnings remain; no suppression.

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

# V4.1.1 — Build stabilization

Operator evidence: V4.1.0 debug APK build succeeded with Flutter 3.47.2/Dart 3.13.2, SDK 36.1.0, Java 21. Gradle 8.14.0, AGP 8.11.1 and Kotlin 2.2.20 are unchanged byte-for-byte. Future-support warnings and Java source/target 8 warnings from build output are separate from Flutter Analyze diagnostics and are not suppressed or claimed fixed. Visual Studio C++ components are only required for Windows desktop builds. No blanket library upgrade.

`VERIFY_AND_BUILD.ps1`: root/version 4.1.1+7 check; captures full output and exit codes; resolves and verifies pinned test dependencies; preserves resolved lockfile and hash; strict analyze; test and Android debug build independently after successful resolution; checks APK presence and hash if built; generates log ZIP automatically. `-Format` formats this working copy only. No `flutter clean`, cache deletion, install/uninstall or data changes. PowerShell syntax not executed here (no pwsh). Flutter/Dart/Android SDK not available; no new APK.

---

## Historical V4.1.0 record — superseded where applicable

# Build toolchain

Android source/configs and lockfile unchanged byte for byte from V4.0.0: Gradle wrapper 8.14, AGP 8.11.1, Kotlin 2.2.20, compileSdk 36, targetSdk 35, NDK 28.2.13676358, Java and Kotlin bytecode target 11. Java 21 can run Gradle; successful V3 build is operator evidence only. The compatibility of this exact V4.1 source remains unverified. Flutter SDK/Dart/Android SDK not available here; Java 21 only. No APK.

VERIFY_AND_BUILD.ps1 checks project name/version, records command executable, complete per-stage output and exit code, captures version/doctor/pub get/optional format/strict analyze/test/debug build. Test and build still run after analyzer nonzero if dependencies resolve. Every executed command is checked and final exit nonzero if any failed. `-Release` optional; `-SkipBuild` explicit non-acceptance. If exit 0 but APK missing, fail; SHA256 if file present. PowerShell 5.1 syntax designed but not executed here (no pwsh). Original release build signing uses debug key: not production signing. Never uninstall original or install over real data until matching signature and tested migration. `verification_logs` contain local paths; share only necessary sanitized logs.
