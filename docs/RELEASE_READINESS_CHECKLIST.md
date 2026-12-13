# V9 current status — source release candidate; NOT production approved
No release approval. Strict analyzer, 54 Dart tests, debug build, Android migration/restore, printer and real activity acceptance pending.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7.0.1 gate
- [x] V7.0.0 evidence inspected; original manifest and current source diff verified.
- [x] 63/63 host checks pass; V10 and previous repositories preserved.
- [x] Same receipt widget test strengthened; 44 declared cases retained.
- [ ] V7.0.1 focused test, strict analyzer, full 44/44, debug APK build.
- [ ] Real Android device, migration, backup/restore, release signing and all commercial blockers.

---

## Historical record — superseded where applicable

# V7 gate
- [x] Actual V6 evidence verified; unchanged old test sources and lock/native config.
- [x] Host 63 tests passed; V10 additive fixture checks.
- [ ] V7 strict analyzer, 44 expected Flutter tests, APK debug.
- [ ] Real device V10 migration and encrypted restore, cashier workflows and printed receipts.
- [ ] Remaining requirements / commercial approval. No production installation recommended yet.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

Major remaining blockers: customer receivables/settlement/credit sale/partial payment, paid purchase returns, historical exact-money migration/openings/full accounting, FX and inclusive tax/item discount, full vouchers and shift close. Serial/warranty and per-lot count, comprehensive XLSX/full export and advanced filters, all RBAC, full UI/UX redesign and bilingual/accessibility/tablet verification, full setup (payment/units/currency/modules and resume after restart), invoice customization and printing, real Android backup and performance, complete end-to-end business acceptance. No complete commercial closure.


---

## Historical record — superseded where applicable

# V5 — remaining commercial blockers

- Customer credit and collection, mixed tenders beyond one cash/one wallet, deposits, partial outstanding payment, paid purchase refunds, comprehensive vouchers and shift close remain incomplete. No new independent engine was created.
- Historical REAL migration, balanced opening balances, editable chart of accounts, complete general ledger/statutory trial balance/income statement, FX and multi-currency reconciliation remain incomplete. Exact minor-unit sale calculations do not make legacy REAL balances precise.
- Serial numbers/warranties, per-lot count, product bulk import/export and advanced filters, complete inventory valuation/accounting of all movements and fractional base-unit model remain incomplete. Existing FEFO and integer base conversions retained.
- Dynamic setup/currency/tender policy/module toggles/shortcut and dashboard layout customization, full invoice/print designer, full bilingual visual redesign, accessibility and tablet testing not complete. Existing custom business supports fabrics/wholesale through custom activity; no all-business E2E evidence.
- Whole-system RBAC, audit and backup/restore on real Android, performance and actual device security validation remain open. Existing encrypted backup service unchanged. No new real Android run. Validate rollback using synthetic clone; never uninstall current app or replace production DB to test.
- No claim of commercial readiness: V5 Flutter analyze/test/build and every business E2E are pending. No APK included. The prior V4.1.1 baseline passes do not transfer to V5.

# V5.0.0 — validation result

- Host Python 3.13.5 / SQLite 3.46.1: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` → 55/55 PASS, including all 52 inherited host checks; see `HOST_TEST_LOG.txt`. Inherited tests emit ResourceWarning for unclosed synthetic DB handles; no failures. 3 new tests run SQL literally extracted from actual Dart repositories against synthetic rows: sales totals and profit excluding refunded tax, two-tender listing without duplication, prospective journal period tax and stock adjustment. These tests do not execute Dart transaction code.
- All seven inherited Dart test files (25 test cases) byte-identical to V4.1.1. Six new tests in `test/v5_checkout_integration_test.dart` execute domain rules, production `SaleRepository.postSale` and `RefundRepository.postRefund` in FFI transactions, refund rollback, authorization/oversell rollback, production inventory count posting, and stored menu order. 31 total cases expected; none run for V5 in this environment. Do not equate code-written with passed.
- Flutter/Dart/Android SDK/PowerShell unavailable here. V5 analyze, format, test, APK, integration on actual Android, UI acceptance, performance and signing not run. Run `VERIFY_AND_BUILD.ps1` locally. Previous V4.1.1 success is operator evidence only.
- No existing file removed; inherited schema and migration files, DB helper, all prior tests, analyzer config, Android/iOS files byte-identical. No new schema/table or conversion. Version 5.0.0+8, DB 9, 55 tables, application ID and DB name unchanged.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — Verification gate

- [x] Read complete V4.1.0 operator evidence; identify 161 diagnostic sites and FFI compile cause.
- [x] Source fixes, exact test dependency pins, retained strict analyzer configuration.
- [x] Host Python/SQLite suite 52/52; no schema change and no source removals.
- [ ] Local dependency resolution with exact FFI/SQLite versions.
- [ ] Strict Flutter Analyze: No issues found.
- [ ] All 25 declared Dart/Flutter tests pass.
- [ ] Fresh Android debug APK build; device and independent migration acceptance.
- [ ] Full commercial readiness and signing (not in stabilization scope).

---

## Historical V4.1.0 record — superseded where applicable

# V4.1.0 — current update

V4.1 remains not production approved. Required: valid Flutter analyzer log, all Flutter tests, APK build, Android migrations/restore, financial reconciliation/opening and all incomplete functions. See PRODUCTION_READINESS_REPORT.md.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: NOT PRODUCTION APPROVED. الشروط الحالية في PRODUCTION_READINESS_REPORT.md. لا تعتبر تحقق SQL قبول Flutter أو اعتماد المحاسبة.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# Release readiness — NOT production approved

- [x] أرشيف مستقل عن V2، ترحيل إضافي V7، عدم حذف مسارات أصلية.
- [x] اختبارات SQLite الفعلية للمخطط وحفظ السجلات الاصطناعية.
- [x] اختبار مرجعي مستقل لصيغة التشفير ورفض العبث، وليس مكتبة Dart.
- [ ] حل الاعتماديات وDart format/Flutter analyze/test بنجاح.
- [ ] اختبار Flutter لقاعدة V4/V5/V6 موجودة وتثبيت جديد، ترحيل فعلي sqflite ونسخ واستعادة كاملة.
- [ ] اختبار كل شاشة ومسار وأذونات القراءة والكتابة، العربية والإنجليزية، الوصول والأداء.
- [ ] مراجعة مالية واعتماد سياسة أموال موحدة وترحيل ومطابقة، قيد مزدوج، ضرائب ومديونيات ودفعات.
- [ ] دفعات وصلاحية وتسلسل وتالف متكامل، بقية المحركات والمتغيرات والنسخ والأمان حسب REMAINING_ISSUES.
- [ ] بناء APK وتحقق التوقيع الأصلي والتوافق مع النسخة المثبتة. لا uninstall ولا reset.

لا تعتمد أي بند غير مؤشر عليه. حتى البنود المؤشرة محدودة باختبارات المضيف؛ راجع TEST_REPORT.md. لا يوجد سجل تحليل/بناء أرسله المستخدم في أمر V3 المرفق، فلا يمكن معالجة أخطاء جهاز غير متاحة. استخدم VERIFY_AND_BUILD.ps1 ثم راجع سجل verification_logs.
