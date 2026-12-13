# V7.0.1 — current verification
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.
See VERIFIED_V700_BASELINE.md and STABILIZATION_V701.md. 44 declared tests preserved; 43 tests other than the repaired widget test are unchanged. The lockfile, analyzer rules and native config are byte-identical to V7.0.0. No SDK upgrade, no APK.

---

## Historical record — superseded where applicable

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

# V4.1.1 — Actual verified V4.1.0 baseline

Both operator attachments read in full; the 7-entry evidence ZIP passed CRC check. Its consolidated verification file matches the supplied standalone report after normalizing newline encoding. All 6 per-command output files occur in that report. No raw local paths or account names copied into the distribution.

- Evidence ZIP SHA-256: `5d1ecc357f9b438a6e1cd8363ad68412a445570799d3375c23bf3d46e031017c`.
- Report SHA-256: `46ad658f98efcfa071e92a87e9f67d35fb0ffd64d4b4ed3a9ce8541bbd99da57`.
- Date: 13 Dec 2026, correct `universal_retail_v410` project directory.
- Flutter 3.47.2, Dart 3.13.2, Android SDK 36.1.0, Java 21.0.10. Doctor exit 0; Windows Visual Studio C++ components missing (not an Android build failure).
- Pub get exit 0. 161 analyzer issues (154 info, 7 warnings, zero errors); strict analyze exit 1.
- Test exit 1; final runner summary +13 -3, with loading/compiler failures reported for v8 integration, v9 integration and backup_cipher test. The repeated compiler exit is not evidence of a failed encryption assertion. Primary compiler error: sqflite_common_ffi 2.3.5 imports sqlite3/open.dart while resolver selected sqlite3 3.9.3. OperatingSystem and open are subsequently undefined.
- Debug APK build exit 0 in 80.2s; actual file not attached. Build output reported deprecated future support for Gradle 8.14.0, AGP 8.11.1, Kotlin 2.2.20, and Java 8 bytecode warnings in compilation. No basis to upgrade the successful production build stack for this stabilization patch.
- V4.1.1 is a different source revision. These operator results do not establish its analyzer, test or APK status.

---

## Historical V4.1.0 record — superseded where applicable

# Verified baseline — V4.1.0

- `Retail_V3_Verification.txt`: Windows PowerShell 5.1، مجلد `universal_retail_v300`. الأوامر `flutter doctor -v` و`flutter pub get` خرجت 0؛ `flutter analyze` خرج 1؛ `flutter test` و`flutter build apk --debug` خرجا 0. لا يوجد نص مخرجات التحليل والاختبارات والبناء الكامل. لا يوجد APK مرفق للتحقق منه. أرقام 197 (8 warnings / 189 infos / 0 errors) و12/12 وFlutter 3.47.2 وDart 3.13.2 وSDK 36.1.0 وJava 21 هي تفاصيل **أبلغ بها المستخدم**، لا يمكن استخراجها من السجل نفسه. لا ننسبها إلى V4 أو V4.1.
- `Retail_V4_Verification.txt`: مسار جميع أوامر Flutter هو `H:\OQ\oq-cybershield`. يعرض خطأ إيقاف pipeline ثم أعمال مشروع CyberShield؛ لا توجد نتائج Flutter ولا رموز خروج لهذه الأوامر. لا يصلح دليلًا على نجاح أو فشل V4 للمتاجر أو على ملاحظات المحلل. نحتاج نتيجة صحيحة من مجلد المتاجر.
- baseline المصدر هو أرشيف V4.0.0 الذي تم تسليمه سابقًا، وليس V3 أو مشروع CyberShield. لا يتوفر سجل محلي صالح لـV4.0.0؛ لا يجوز استنتاج Zero Issues.
- البيئة الحالية Python 3.13.5، SQLite 3.46.1، OpenJDK 21.0.12.1. Flutter وDart وPowerShell غير متوفرة، ومحاولة الوصول لمصدر SDK عبر storage.googleapis.com فشلت في حل DNS. Android SDK غير متاح للبناء. لا تثبيت أو ترقية اعتماديات تمت.
- من مجلد V4.1 شغّل `VERIFY_AND_BUILD.ps1 -Format` عبر PowerShell؛ أرسل `verification_logs/<timestamp>/analyze.txt`, `test.txt`, `apk_debug.txt`, `results.csv`, `verification.txt`. لا يعتمد الفحص على transcript فقط. إذا أردت تشخيص V4 الأصلي، شغّل الأوامر من مجلده الحقيقي مع `2>&1 | Tee-Object -FilePath ...` وسجل رمز الخروج مباشرة بعد كل أمر.
