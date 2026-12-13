# V9.1.1 — Not production approved

Known V9.1.0 compiler errors and one widget-test setup defect repaired in source. Host lexical/SQLite checks 75/75. Official Dart format, analyzer, full Flutter suite, debug/release APK and Android runtime remain unverified. No claim of zero invisible text, zero runtime exceptions, or no functional regression on a real device. Existing commercial and UX gaps retained.

---

## Historical record (not current verification evidence)

# V9.1.0 — بوابات الجاهزية

Source release candidate only. Host tests and file verification pass, but no current Flutter analysis, Dart execution or Android build/device acceptance. Use independent test data; never uninstall original application to bypass signing mismatch. Keep original signing key and verified backup. Required next local gates: targeted test, strict analyzer, full suite, debug APK, actual screenshots across themes, font and screen sizes, login switch/credit/attendance/backup test. See remaining issues. No claim of zero errors or no data loss on physical device.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
- Full screen-by-screen visual redesign is not closed: seven untouched UI files and many directly modified screens only have targeted status, layout or localization edits. Full English, RTL/LTR, accessibility, keyboard, contrast on every custom widget, all dialogs and tablet testing remain open.
- Full appearance templates, icons, safe optional-section expansion, dashboard options and per-group preview/reset need further work. Initial setup remains six stages, checkpoints only, YER; full activity/payment/units/fields configuration and automatic unsaved edit recovery incomplete.
- Receipt designer supports two heading styles, footer, terms, logo reference and PDF preview/save/print/share; not an arbitrary layout editor, not all paper sizes, no printable collection/payment vouchers, no immutable PDF archive. Legacy receipt decoration unknown; missing logo omitted; actual printing/backup/device integration untested.
- Historical accounting/opening balances/full statements, FX, multi-currency, serial/warranty, per-lot count, paid purchase returns, XLSX, and complete RBAC remain open. Existing commercial logic preserved; sale insert adds presentation-only columns and backup schema handling extended. No forced balance conversion.
- V11 migration tested only on SQLite fixtures. Android run/migration/restore/release signing and new Flutter suite not run. Keep V8 and backups, do not upgrade actual store until acceptance and signing certificate verification.
V8 Flutter success (49/49, strict analyze, debug APK) is operator-reported in the current order. The referenced V8 verification logs were not available in the current environment; no independent Flutter log verification claimed. V8 source manifest independently verified 302/302. V9: 69/69 Python/SQLite host checks passed; 49 prior Dart cases retained byte-for-byte, 5 new cases written, expected total 54; no Flutter/Dart/Android SDK or PowerShell available here. No V9 APK, analyzer result or device runtime claim.

---
## Historical record (superseded where applicable)

# V8 current status — not production approved
- Exact corrected V7.0.1 operator test integrated; baseline 44 tests and debug build actually passed on operator device. Fixed report has no new strict analysis. New V8 49 Dart/Flutter tests expected (44 inherited, 5 new); not executed here.
- Six-step setup with secure checkpoint/resume and initial unit/zero wallet/optional section visibility. Only saved checkpoints restored; no password persisted; not full 16-function closure. YER only; custom fields, per-product units, taxes and payment rules configured after setup.
- Responsive role shells, scrollable role selector, constrained logins, grouped identity editor and font scale; actual POS PDF share action. Existing screens not all redesigned; full EN/LTR, accessibility, device render tests and complete invoice designer not closed. Existing reprints use historical financial/identity fields where present, current decorative footer; full historical layout/terms snapshot open.
- Financial and stock engines/schema V10 unchanged. Opening balances, complete historical accounting/FX, full financial statements, cash purchase refunds, printable vouchers, serial/warranty and per-batch inventory counts, XLSX and full RBAC remain open. No forced conversion or speculative financial changes.
- Release debug signing fallback removed, external credentials required. Actual Gradle release/debug builds and Android acceptance pending; keep original signing certificate and real data untouched. See ANDROID_RELEASE_SIGNING_GUIDE.md and ANDROID_DEVICE_ACCEPTANCE.md.
- 66/66 host checks passed (SQLite fixtures and source checks); no Flutter SDK/Dart/Android SDK/PowerShell here. No APK delivered. Do not claim commercial readiness.

---
## Historical record (superseded where applicable)

# V7.0.1 — stabilization candidate, NOT production approved
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.
All commercial blockers in REMAINING_ISSUES.md remain open as applicable; no production approval, no Android migration/device acceptance, and inherited Release signing is debug. No broad changes beyond the specific regression.

---

## Historical record — superseded where applicable

# V7 — production NOT approved
V6 verified baseline: Pub get / strict analyze (0 issues) / 37 tests / APK debug pass on user's device. V7 host SQL/source 63/63 pass. V7 Flutter analyzer, 44 expected tests, APK debug, real-device migration, POS/customer receipt/return E2E, visual/print, backup restore and performance not run. Full commercial closure unmet: opening and historical accounting, FX, serials/warranty, direct XLSX, full redesign, customization/wizard/invoice, full RBAC. No APK attached. Gate: strict analyzer exit 0, all tests pass, build and Android acceptance on separate database, compare real DB copy balances and signing, verify encrypted restore. Use synthetic test store until all applicable blockers resolved. Do not overwrite V6 or delete old app/DB.
