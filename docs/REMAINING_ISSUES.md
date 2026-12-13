# V9.1.1 — Remaining verification and limitations

- V9.1.0 actually failed compilation and V6 display widget test. V9.1.1 corrects the two malformed widget trees, four const diagnostics and display test setup. The 75 host checks passed but official Dart formatting, Flutter Analyze, 59 expected Flutter cases, APK and runtime have not been executed here. Further compile/runtime or functional defects may be exposed by actual verification. Do not install over real store data until checks pass.
- No new commercial development: all V9.1.0 incomplete UI/UX, session/credit permissions, finance and inventory items below remain unchanged. Do not treat this patch as full FUTURE 2040 or production approval.
- Inherited Gradle/AGP/Kotlin future deprecation and Python SQLite ResourceWarnings are not Dart compilation fixes. No dependency or build tool upgrades. Android signing and actual device/offline/migration verification remain pending.

---

## Historical record (not current verification evidence)

# V9.1.0 — النواقص الحالية

**Not a complete UX or commercial acceptance release.**
- No Flutter/Dart/Android SDK/PowerShell: analyzer, 58 expected Flutter tests, APK, runtime, screenshots and migration on Android not run.
- Full redesign of all screens and all nested controls not completed; see inventory. Complete visual parity with references, contrast for every hard-coded style, complete RTL/LTR translation and system text-scaler/responsive validation pending.
- Appearance Studio lacks favorites/recent, complete per-element customization, full live app preview, and all safe optional modules.
- Session UUID linked to common audit writes only; old actor fields unchanged. No comprehensive session revocation/activity detection or forced clean-up of every legacy state. Role selection retained; account role is authoritative in authentication.
- Attendance policy uses explicit login/logout; uncertain records require manager actual end time. No trusted server clock or midnight splitting.
- Worker delegated credit works in source; add/edit customer still manager, customer statement sharing and standalone sync absent.
- Finance UI improved in selected lists; no full wallet detail, transfers, expense classification charts, all report periods/exports or complete financial redesign.
- Native icon resources verified structurally only.
- New commercial scope intentionally deferred: FX, serials, historical accounting/opening balances, batch counts, cash purchase return, XLSX and full legacy RBAC. No new DDL.
- V9 expected 54 Dart tests not independently confirmed by logs; all files retained. Previous V8 results user-reported, not current proof.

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

# V7.0.1 — current remaining issues (not production approved)
- V7.0.0 actual Flutter result: 43 pass / 1 fail, with strict analyzer and debug APK passing. The failing receipt widget test is repaired in source; V7.0.1 focused/full Flutter verification and build are pending. 63 host tests passed. No assertion weakened or skipped.
- Independent review: 39 of 50 UI source files remained unchanged versus V6 (the existing V7 inventory confirms 39 unchanged rows of 50). Full screen redesign, accessibility and device verification remain incomplete; V7.0.1 only adds identity editor keys. No broad redesign was requested for this patch.
- Full section customization remains incomplete. Initial setup remains four steps; persistent progress/resume and complete financial setup are open. Invoice designer and print/receipt options remain partial.
- Historical accounting and opening balances/full statements, financial migration/reconciliation, FX and multi-currency remain incomplete. Serial/warranty, per-lot counts, paid purchase returns, XLSX and advanced import/export remain open. Existing credit service behavior is unchanged, with V7 integration tests passing in the supplied suite except the unrelated widget failure; Android financial workflows remain unverified.
- Full service-level RBAC and security audit remain incomplete. Existing Android release build uses `signingConfigs.debug` (android/app/build.gradle.kts or equivalent existing file); must configure and verify the correct private release key before distribution or updating a real store. Unchanged intentionally in this stabilization patch.
- Android execution, V10 migration on an actual device/real database copy, print and performance tests, backup/restore on Android are incomplete. No production installation or database replacement approved. Keep an encrypted backup and preserve the existing signed app. Host checks are not device evidence.

---

## Historical record — superseded where applicable

# V7 — current blockers, not production approved
- Credit/deposit/collection/return, limits, statements, report and V10 restore are implemented in source but need strict analyzer and actual Dart/Android tests. Standalone printable receipts, persistent receipt retry across process crash, granular credit permissions, historical debt collection/reconstruction are not closed.
- Historical REAL fields/aggregates, opening balances, full GL/chart of accounts/full trial balance/income statement/financial position/period close and cash purchase refunds remain incomplete. New exact credit records do not certify historical balances. No forced conversion.
- FX, multi-currency tender accounts and historical rates not implemented. Checkout supports cash and one wallet plus debt; later separate collections supported, not arbitrary multi-wallet settlement. Tax inclusive and line-level editing remain incomplete.
- Serial numbers/warranty, per-lot inventory count, full damaged/lost workflow, some supplier return cases remain incomplete.
- XLSX direct, advanced column mapping, import linked variants/units/batches/images not implemented. CSV V6 catalog-only remains.
- Full redesign/all screens and dialogs responsive/a11y/English/RTL-LTR parity incomplete; new account screen Arabic-first. Footer and debt card added, not a full invoice designer; no snapshot of current decorative footer, no full logo/print size/layout customization. Reprints use current decorative footer; financial snapshots are unchanged. Setup wizard remains four steps; persistence/resume and full financial initialization incomplete.
- Complete RBAC and device security audit incomplete. Backup is logical encrypted snapshot of known tables and managed PNG assets, not full arbitrary product file backup. Physical pre-migration copy is not encrypted. V10 actual restoration unverified.
- SDK not present in host: no V7 Flutter analysis/test/build or real-phone E2E/performance/printing. Preserve V6 stable release; no production install or database replacement until test on separate copy; migration downgrade not supported without restoring matching pre-upgrade backup.
