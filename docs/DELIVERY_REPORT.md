# V9.1.1 — Delivery

Version 9.1.1+15; stabilization only. Exact V9.1.0 baseline manifest 342/342 verified. 75/75 host checks, 59 expected Flutter cases (58 retained, one added), no SDK/runtime execution. No new DDL or dependencies. See STABILIZATION_V911.md. Single full-source ZIP; no APK.

---

## Historical record (not current verification evidence)

# V9.1.0 — التسليم

Version 9.1.0+14. Full V9 source retained; no deletion. Base manifest 312/312, protected byte comparison 74 files. Host 73/73. Four new Dart tests, 58 expected total unrun. Database V11, same app id/name/lock/build settings. Single archive; no APK. See REMAINING_ISSUES.md.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
V8 Flutter success (49/49, strict analyze, debug APK) is operator-reported in the current order. The referenced V8 verification logs were not available in the current environment; no independent Flutter log verification claimed. V8 source manifest independently verified 302/302. V9: 69/69 Python/SQLite host checks passed; 49 prior Dart cases retained byte-for-byte, 5 new cases written, expected total 54; no Flutter/Dart/Android SDK or PowerShell available here. No V9 APK, analyzer result or device runtime claim.

App 9.0.0+13, DB V11, same ID and DB name. 313 files including manifest; 85 modified, 10 new, zero removed. Protected inputs byte-identical: 107. 43/50 direct UI modifications; not a quality metric.

Changed:
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ARCHITECTURE.md`
- `docs/BUILD_TOOLCHAIN_REPORT.md`
- `docs/BUSINESS_ACCEPTANCE_TESTS.md`
- `docs/CHANGELOG.md`
- `docs/COMPLETE_SCREEN_INVENTORY.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DELIVERY_REPORT.md`
- `docs/DEPENDENCY_COMPATIBILITY_REPORT.md`
- `docs/DESIGN_SYSTEM.md`
- `docs/DYNAMIC_CUSTOMIZATION_MATRIX.md`
- `docs/FILE_MANIFEST.tsv`
- `docs/FINAL_CLOSURE_MATRIX.md`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FINANCIAL_CLOSURE_MATRIX.md`
- `docs/FINANCIAL_ENGINE.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/ONBOARDING_ACCEPTANCE_TESTS.md`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/RBAC_COVERAGE_MATRIX.md`
- `docs/REGRESSION_TEST_REPORT.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/SCREEN_BY_SCREEN_REDESIGN_REPORT.md`
- `docs/TEST_REPORT.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `lib/app.dart`
- `lib/core/constants/app_constants.dart`
- `lib/core/database/database_helper.dart`
- `lib/core/store/setup_draft.dart`
- `lib/core/store/store_profile.dart`
- `lib/core/theme/retail_design.dart`
- `lib/features/retail/data/backup_repository.dart`
- `lib/features/retail/presentation/backup_screen.dart`
- `lib/features/retail/presentation/batch_screen.dart`
- `lib/features/retail/presentation/catalog_transfer_screen.dart`
- `lib/features/retail/presentation/customer_credit_screen.dart`
- `lib/features/retail/presentation/customer_screen.dart`
- `lib/features/retail/presentation/inventory_count_screen.dart`
- `lib/features/retail/presentation/journal_screen.dart`
- `lib/features/retail/presentation/reconciliation_screen.dart`
- `lib/features/retail/presentation/refund_screen.dart`
- `lib/features/retail/presentation/retail_screens.dart`
- `lib/features/retail/presentation/trial_movement_screen.dart`
- `lib/modules/manager/data/repositories/sale_repository.dart`
- `lib/modules/manager/presentation/screens/attendance_screen.dart`
- `lib/modules/manager/presentation/screens/cashbox_screen.dart`
- `lib/modules/manager/presentation/screens/display_preferences_screen.dart`
- `lib/modules/manager/presentation/screens/expenses_screen.dart`
- `lib/modules/manager/presentation/screens/products_screen.dart`
- `lib/modules/manager/presentation/screens/purchase_detail_screen.dart`
- `lib/modules/manager/presentation/screens/purchase_form_screen.dart`
- `lib/modules/manager/presentation/screens/purchases_screen.dart`
- `lib/modules/manager/presentation/screens/reports_screen.dart`
- `lib/modules/manager/presentation/screens/sales_screen.dart`
- `lib/modules/manager/presentation/screens/settings_screen.dart`
- `lib/modules/manager/presentation/screens/store_identity_screen.dart`
- `lib/modules/manager/presentation/screens/supplier_detail_screen.dart`
- `lib/modules/manager/presentation/screens/supplier_form_screen.dart`
- `lib/modules/manager/presentation/screens/supplier_payment_screen.dart`
- `lib/modules/manager/presentation/screens/suppliers_screen.dart`
- `lib/modules/manager/presentation/screens/users_screen.dart`
- `lib/modules/manager/presentation/screens/wallet_detail_screen.dart`
- `lib/modules/manager/presentation/screens/wallets_screen.dart`
- `lib/modules/worker/presentation/screens/worker_attendance_screen.dart`
- `lib/modules/worker/presentation/screens/worker_change_password_screen.dart`
- `lib/modules/worker/presentation/screens/worker_expenses_screen.dart`
- `lib/modules/worker/presentation/screens/worker_more_screen.dart`
- `lib/modules/worker/presentation/screens/worker_my_sales_screen.dart`
- `lib/modules/worker/presentation/screens/worker_pos_screen.dart`
- `lib/modules/worker/presentation/screens/worker_profile_screen.dart`
- `lib/modules/worker/presentation/screens/worker_settings_screen.dart`
- `lib/modules/worker/presentation/screens/worker_sync_screen.dart`
- `lib/shared/screens/change_password_screen.dart`
- `lib/shared/screens/first_run_wizard_screen.dart`
- `lib/shared/screens/splash_screen.dart`
- `lib/shared/widgets/confirm_logout_dialog.dart`
- `pubspec.yaml`
- `tools/verify_release_v600.py`
- `tools/verify_release_v700.py`
- `tools/verify_release_v800.py`

New:
- `docs/ACCESSIBILITY_REPORT.md`
- `docs/INVOICE_DESIGNER_REPORT.md`
- `docs/LOCALIZATION_COVERAGE.md`
- `docs/VERIFIED_V800_BASELINE.md`
- `docs/schema_v11_additions.sql`
- `lib/core/store/receipt_presentation.dart`
- `lib/core/store/receipt_schema.dart`
- `lib/shared/screens/receipt_preview_screen.dart`
- `test/v9_presentation_test.dart`
- `tools/verify_release_v900.py`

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

# V7.0.1 stabilization delivery
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.

- App version 7.0.1+11; DB V10, `toy_store.db`, `com.toystore.toy_store_pos` unchanged.
- 294 files; 31 changed vs V7.0.0; 2 new documentation files; 0 removed. Original 291-entry manifest verified prior to changes. Current manifest lists every file except itself.
- All 44 Dart tests retained; only the one failing test modified. 63 host checks passed. No Flutter SDK/Android SDK/PowerShell here, no new APK.
- All business repositories, schema and migration files, other UI files, analyzer config, lockfile and native project config are byte-identical. Two host version assertions updated to accept patch version while retaining the original checks. No production data opened or altered; device-level no-data-loss and regression remain unverified.

## Changed paths
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ACCOUNTING_ACCEPTANCE_TESTS.md`
- `docs/BUILD_TOOLCHAIN_REPORT.md`
- `docs/CHANGELOG.md`
- `docs/COMPLETE_SCREEN_INVENTORY.md`
- `docs/CUSTOMER_CREDIT_TESTS.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/DELIVERY_REPORT.md`
- `docs/DEPENDENCY_COMPATIBILITY_REPORT.md`
- `docs/DYNAMIC_CUSTOMIZATION_MATRIX.md`
- `docs/FILE_MANIFEST.tsv`
- `docs/FINAL_CLOSURE_MATRIX.md`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FLUTTER_ANALYSIS_REMEDIATION.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/REGRESSION_TEST_REPORT.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/TEST_REPORT.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `docs/VERIFIED_BASELINE.md`
- `lib/core/constants/app_constants.dart`
- `lib/modules/manager/presentation/screens/store_identity_screen.dart`
- `pubspec.yaml`
- `test/v7_receipt_widget_test.dart`
- `tools/verify_release_v600.py`
- `tools/verify_release_v700.py`

## New paths
- `docs/STABILIZATION_V701.md`
- `docs/VERIFIED_V700_BASELINE.md`

---

## Historical V7.0.0 delivery

# V7 delivery — one source package
Baseline verified V6, exact dependency/native build config and old Flutter tests retained. Additive V10 migration, customer credit path and report integration, limited UI/receipt customization. No parallel engine, no APK. Host tests 63/63; V7 Flutter unrun. 44 expected Flutter tests. See current closure and readiness reports. `FILE_MANIFEST.tsv` is final authoritative per-file diff excluding itself. All original paths remain.

## New files (before manifest)
- `docs/ACCOUNTING_ACCEPTANCE_TESTS.md`
- `docs/CUSTOMER_CREDIT_TESTS.md`
- `docs/FINAL_CLOSURE_MATRIX.md`
- `docs/MULTI_CURRENCY_VALIDATION.md`
- `docs/RBAC_COVERAGE_MATRIX.md`
- `docs/SERIAL_NUMBER_ACCEPTANCE_TESTS.md`
- `docs/VERIFIED_V600_BASELINE.md`
- `docs/schema_v10_additions.sql`
- `lib/features/retail/data/credit_repository.dart`
- `lib/features/retail/data/credit_schema.dart`
- `lib/features/retail/presentation/customer_credit_screen.dart`
- `test/v7_credit_integration_test.dart`
- `test/v7_receipt_widget_test.dart`
- `tools/verify_release_v700.py`

## Changed files (before manifest and this delivery report)
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ACCOUNTING_RECONCILIATION.md`
- `docs/ARCHITECTURE.md`
- `docs/BUILD_TOOLCHAIN_REPORT.md`
- `docs/BUSINESS_ACCEPTANCE_TESTS.md`
- `docs/BUSINESS_SCENARIOS_TESTS.md`
- `docs/CHANGELOG.md`
- `docs/COMPLETE_SCREEN_INVENTORY.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DEPENDENCY_COMPATIBILITY_REPORT.md`
- `docs/DESIGN_SYSTEM.md`
- `docs/DYNAMIC_CUSTOMIZATION_MATRIX.md`
- `docs/END_TO_END_TEST_MATRIX.md`
- `docs/FEATURE_PARITY_MATRIX.md`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FINANCIAL_ACCEPTANCE_TESTS.md`
- `docs/FINANCIAL_CLOSURE_MATRIX.md`
- `docs/FINANCIAL_ENGINE.md`
- `docs/FLUTTER_ANALYSIS_REMEDIATION.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/IMPORT_EXPORT_GUIDE.md`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/REGRESSION_TEST_REPORT.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/SECURITY_REPORT.md`
- `docs/SECURITY_VALIDATION.md`
- `docs/TEST_REPORT.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `docs/USER_GUIDE_AR.md`
- `lib/core/constants/app_constants.dart`
- `lib/core/database/database_helper.dart`
- `lib/core/store/store_profile.dart`
- `lib/features/retail/data/backup_repository.dart`
- `lib/features/retail/data/reconciliation_repository.dart`
- `lib/features/retail/data/refund_repository.dart`
- `lib/features/retail/domain/journal_rules.dart`
- `lib/features/retail/presentation/backup_screen.dart`
- `lib/features/retail/presentation/customer_screen.dart`
- `lib/features/retail/presentation/refund_screen.dart`
- `lib/modules/manager/data/repositories/customer_repository.dart`
- `lib/modules/manager/data/repositories/report_repository.dart`
- `lib/modules/manager/data/repositories/sale_repository.dart`
- `lib/modules/manager/presentation/screens/display_preferences_screen.dart`
- `lib/modules/manager/presentation/screens/home_screen.dart`
- `lib/modules/manager/presentation/screens/reports_screen.dart`
- `lib/modules/manager/presentation/screens/sales_screen.dart`
- `lib/modules/manager/presentation/screens/store_identity_screen.dart`
- `lib/modules/worker/presentation/screens/worker_my_sales_screen.dart`
- `lib/modules/worker/presentation/screens/worker_pos_screen.dart`
- `pubspec.yaml`
- `tools/verify_release_v600.py`
- `tools/verify_v7.py`

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.

## Source delta
No removed files.

New paths:
- `docs/BUSINESS_ACCEPTANCE_TESTS.md`
- `docs/COMPLETE_SCREEN_INVENTORY.md`
- `docs/DESIGN_SYSTEM.md`
- `docs/DYNAMIC_CUSTOMIZATION_MATRIX.md`
- `docs/FINANCIAL_CLOSURE_MATRIX.md`
- `docs/IMPORT_EXPORT_GUIDE.md`
- `docs/MASTER_ENGINEERING_ORDER_V6_AR.txt`
- `lib/core/theme/retail_design.dart`
- `lib/features/retail/domain/catalog_csv.dart`
- `lib/features/retail/presentation/catalog_transfer_screen.dart`
- `lib/features/retail/presentation/trial_movement_screen.dart`
- `lib/modules/manager/presentation/screens/display_preferences_screen.dart`
- `test/v6_catalog_display_test.dart`
- `test/v6_display_widget_test.dart`
- `tools/verify_release_v600.py`

Changed paths (excluding manifest and this report):
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ACCOUNTING_RECONCILIATION.md`
- `docs/ARCHITECTURE.md`
- `docs/BUILD_TOOLCHAIN_REPORT.md`
- `docs/BUSINESS_SCENARIOS_TESTS.md`
- `docs/CHANGELOG.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DEPENDENCY_COMPATIBILITY_REPORT.md`
- `docs/END_TO_END_TEST_MATRIX.md`
- `docs/FEATURE_PARITY_MATRIX.md`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FINANCIAL_ACCEPTANCE_TESTS.md`
- `docs/FINANCIAL_ENGINE.md`
- `docs/FLUTTER_ANALYSIS_REMEDIATION.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/REGRESSION_TEST_REPORT.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/SECURITY_REPORT.md`
- `docs/SECURITY_VALIDATION.md`
- `docs/TEST_REPORT.md`
- `docs/UI_SCREEN_INVENTORY.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `docs/UI_UX_DESIGN_SYSTEM.md`
- `docs/USER_GUIDE_AR.md`
- `docs/VERIFIED_BASELINE.md`
- `lib/core/store/store_profile.dart`
- `lib/core/store/store_provider.dart`
- `lib/features/retail/data/journal_repository.dart`
- `lib/features/retail/presentation/journal_screen.dart`
- `lib/modules/manager/data/repositories/product_repository.dart`
- `lib/modules/manager/presentation/screens/home_screen.dart`
- `lib/modules/manager/presentation/screens/more_screen.dart`
- `lib/modules/manager/presentation/screens/products_screen.dart`
- `lib/modules/manager/presentation/screens/settings_screen.dart`
- `lib/shared/screens/first_run_wizard_screen.dart`
- `pubspec.yaml`

---
Historical record:
# V5 integration architecture

Existing Provider + SQLite preserved. Checkout dialog calculates from `InvoiceRules` pure domain; repository recalculates independently. `SaleRepository.createSale` -> database transaction -> `postSale` (shared by actual Dart tests) -> stock and FEFO, existing payment rows, `JournalRules.settlement` and `JournalRepository.post`, audit and held-cart deletion. `RefundRepository.refund` -> transaction -> `postRefund`; uses original line/tender snapshots and cumulative allocations. `InventoryCountRepository.post` -> `postCount` -> actual stock adjustment plus journal. `ReportRepository` and `SaleRepository` queries remain read models. No second ledger or inventory. `StoreProfile` and Provider carry persisted menu settings. This is targeted integration, not a full architecture rewrite or universal dependency injection. See matrix and finance policy.

# V5.0.0 — validation result

- Host Python 3.13.5 / SQLite 3.46.1: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` → 55/55 PASS, including all 52 inherited host checks; see `HOST_TEST_LOG.txt`. Inherited tests emit ResourceWarning for unclosed synthetic DB handles; no failures. 3 new tests run SQL literally extracted from actual Dart repositories against synthetic rows: sales totals and profit excluding refunded tax, two-tender listing without duplication, prospective journal period tax and stock adjustment. These tests do not execute Dart transaction code.
- All seven inherited Dart test files (25 test cases) byte-identical to V4.1.1. Six new tests in `test/v5_checkout_integration_test.dart` execute domain rules, production `SaleRepository.postSale` and `RefundRepository.postRefund` in FFI transactions, refund rollback, authorization/oversell rollback, production inventory count posting, and stored menu order. 31 total cases expected; none run for V5 in this environment. Do not equate code-written with passed.
- Flutter/Dart/Android SDK/PowerShell unavailable here. V5 analyze, format, test, APK, integration on actual Android, UI acceptance, performance and signing not run. Run `VERIFY_AND_BUILD.ps1` locally. Previous V4.1.1 success is operator evidence only.
- No existing file removed; inherited schema and migration files, DB helper, all prior tests, analyzer config, Android/iOS files byte-identical. No new schema/table or conversion. Version 5.0.0+8, DB 9, 55 tables, application ID and DB name unchanged.

# V5 — remaining commercial blockers

- Customer credit and collection, mixed tenders beyond one cash/one wallet, deposits, partial outstanding payment, paid purchase refunds, comprehensive vouchers and shift close remain incomplete. No new independent engine was created.
- Historical REAL migration, balanced opening balances, editable chart of accounts, complete general ledger/statutory trial balance/income statement, FX and multi-currency reconciliation remain incomplete. Exact minor-unit sale calculations do not make legacy REAL balances precise.
- Serial numbers/warranties, per-lot count, product bulk import/export and advanced filters, complete inventory valuation/accounting of all movements and fractional base-unit model remain incomplete. Existing FEFO and integer base conversions retained.
- Dynamic setup/currency/tender policy/module toggles/shortcut and dashboard layout customization, full invoice/print designer, full bilingual visual redesign, accessibility and tablet testing not complete. Existing custom business supports fabrics/wholesale through custom activity; no all-business E2E evidence.
- Whole-system RBAC, audit and backup/restore on real Android, performance and actual device security validation remain open. Existing encrypted backup service unchanged. No new real Android run. Validate rollback using synthetic clone; never uninstall current app or replace production DB to test.
- No claim of commercial readiness: V5 Flutter analyze/test/build and every business E2E are pending. No APK included. The prior V4.1.1 baseline passes do not transfer to V5.

## Changed/new source paths

- `VERIFY_AND_BUILD.ps1`
- `docs/HOST_TEST_LOG.txt`
- `lib/core/constants/app_constants.dart`
- `lib/core/rbac/permission.dart`
- `lib/core/store/store_profile.dart`
- `lib/features/retail/data/inventory_count_repository.dart`
- `lib/features/retail/data/journal_repository.dart`
- `lib/features/retail/data/refund_repository.dart`
- `lib/features/retail/domain/journal_rules.dart`
- `lib/features/retail/presentation/journal_screen.dart`
- `lib/features/retail/presentation/refund_screen.dart`
- `lib/features/retail/presentation/retail_screens.dart`
- `lib/modules/manager/data/repositories/customer_repository.dart`
- `lib/modules/manager/data/repositories/report_repository.dart`
- `lib/modules/manager/data/repositories/sale_repository.dart`
- `lib/modules/manager/presentation/screens/home_screen.dart`
- `lib/modules/manager/presentation/screens/more_screen.dart`
- `lib/modules/manager/presentation/screens/sales_screen.dart`
- `lib/modules/manager/presentation/screens/store_identity_screen.dart`
- `lib/modules/worker/presentation/screens/worker_my_sales_screen.dart`
- `lib/modules/worker/presentation/screens/worker_pos_screen.dart`
- `lib/shared/screens/first_run_wizard_screen.dart`
- `pubspec.lock`
- `pubspec.yaml`
- `lib/features/retail/domain/invoice_rules.dart`
- `test/v5_checkout_integration_test.dart`
- `tools/verify_v5.py`


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — تقرير التسليم

- الأساس: V4.1.0 SHA-256 `3e7be0cb37645f572bd7907506e06aef2ed401ae9210030c6d577ffa2324b14e`.
- إجمالي الملفات: 260؛ جديدة 3؛ معدلة 49؛ دون تغيير 208؛ محذوفة 0.
- 28 ملف Dart من مواقع سجل المحلل؛ 161 تشخيصًا تم التعامل معها مصدريًا، لا نتيجة محلل جديدة. اختبار Widget جديد و3 فحوص مضيف جديدة؛ 52/52 مضيف. 25 اختبار Dart مُعلن (24 محفوظة + واحد جديد) لم تُشغّل في هذا الإصدار.
- قاعدة البيانات 9، 55 جدولًا، الاسم `toy_store.db`، معرف `com.toystore.toy_store_pos`. ملفات مخطط/ترحيل/Android/iOS/analysis_options.yaml وlockfile الموروث دون تغيير. لا إعادة ترحيل ولا تعديل الأرصدة أو قواعد المخزون.
- إصلاح FFI: pin 2.3.5 وsqlite3 2.9.4 (dev only). pub get محلي لازم؛ لا APK جديد. تحذيرات Gradle وAGP وKotlin وJava في سجل البناء السابق لم تُخفَ أو تُعالَج بترقية عشوائية.
- التحقق المحلي: `powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format` ثم أرسل ZIP السجل. لا تستبدل بيانات المتجر الحقيقية قبل التحقق. جميع متطلبات الأعمال غير المكتملة في V4.1.0 لا تزال خارج نطاق هذه الحزمة الإصلاحية.

## New files
- `docs/ANALYZER_DIAGNOSTIC_MAP.tsv`
- `test/settings_radio_regression_test.dart`
- `tools/verify_v411.py`

## Modified files
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/BUILD_TOOLCHAIN_REPORT.md`
- `docs/CHANGELOG.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/DELIVERY_REPORT.md`
- `docs/DEPENDENCY_COMPATIBILITY_REPORT.md`
- `docs/FILE_MANIFEST.tsv`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FLUTTER_ANALYSIS_REMEDIATION.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/REGRESSION_TEST_REPORT.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/SECURITY_VALIDATION.md`
- `docs/TEST_REPORT.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `docs/VERIFIED_BASELINE.md`
- `lib/app.dart`
- `lib/features/retail/data/backup_repository.dart`
- `lib/features/retail/domain/retail_rules.dart`
- `lib/features/retail/presentation/customer_screen.dart`
- `lib/features/retail/presentation/refund_screen.dart`
- `lib/features/retail/presentation/retail_screens.dart`
- `lib/modules/manager/presentation/screens/cashbox_screen.dart`
- `lib/modules/manager/presentation/screens/expenses_screen.dart`
- `lib/modules/manager/presentation/screens/home_screen.dart`
- `lib/modules/manager/presentation/screens/products_screen.dart`
- `lib/modules/manager/presentation/screens/purchase_form_screen.dart`
- `lib/modules/manager/presentation/screens/reports_screen.dart`
- `lib/modules/manager/presentation/screens/sales_screen.dart`
- `lib/modules/manager/presentation/screens/settings_screen.dart`
- `lib/modules/manager/presentation/screens/supplier_detail_screen.dart`
- `lib/modules/manager/presentation/screens/suppliers_screen.dart`
- `lib/modules/manager/presentation/screens/users_screen.dart`
- `lib/modules/manager/presentation/screens/wallet_detail_screen.dart`
- `lib/modules/manager/presentation/screens/wallets_screen.dart`
- `lib/modules/worker/presentation/screens/worker_expenses_screen.dart`
- `lib/modules/worker/presentation/screens/worker_my_sales_screen.dart`
- `lib/modules/worker/presentation/screens/worker_pos_screen.dart`
- `lib/modules/worker/presentation/screens/worker_settings_screen.dart`
- `lib/modules/worker/presentation/screens/worker_sync_screen.dart`
- `lib/shared/screens/change_password_screen.dart`
- `lib/shared/screens/role_selection_screen.dart`
- `lib/shared/screens/splash_screen.dart`
- `pubspec.yaml`
- `test/store_profile_test.dart`

---

## Historical V4.1.0 report

# تقرير التسليم V4.1.0 — غير معتمد للإنتاج

- إجمالي الملفات: 257؛ جديدة 11؛ معدلة 54؛ دون تغيير 192؛ محذوفة 0 مقابل V4.0.0.
- SHA256 لأرشيف الأساس: `e0f952e31cd787177a870d61e2acb02e823ea13a53b905b93f3218c5129c473a`.
- قاعدة البيانات V9: 55 جدولًا، ترحيل إضافي، لا تحويل للأرصدة التاريخية. معرف التطبيق `com.toystore.toy_store_pos` واسم `toy_store.db` ثابتان.
- 49 اختبار Python/SQLite ناجح. 8 اختبارات Dart جديدة غير مشغلة. لا Flutter/Dart/Android SDK/PowerShell هنا، لا APK. سجل V4 المرفق لمشروع مختلف.
- الإضافات: إشعار دائن للمورد محدود بالدين، حماية أرصدة المورد عند تعديل الاتصال، تحرير أسعار المتغيرات وحد إعادة الطلب، باركود داخلي، كشف حركة حساب، تخصيص الخط والخلفية، توافق النسخ V9 وتنظيف ملفات فشل الاستعادة، إصلاحات مصدرية للمحلل، سكربت تحقق يسجل المخرجات والرموز.
- قرارات: عدم تحويل REAL أو افتراض الأرصدة، عدم رد نقدي بلا مسار موثوق، عدم تحديث الاعتماديات، عدم ادعاء Zero Issues. لم تكتمل المحاسبة الشاملة أو الواجهات أو الصلاحيات، راجع REMAINING_ISSUES.md.
- تحقق محلي في مجلد جديد: `powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format`، أرسل results.csv وanalyze.txt وtest.txt وapk_debug.txt وverification.txt من verification_logs.
- البصمات تستثني ملف FILE_MANIFEST.tsv نفسه لمنع المرجع الدائري.

## New files
- `docs/BUILD_TOOLCHAIN_REPORT.md`
- `docs/DEPENDENCY_COMPATIBILITY_REPORT.md`
- `docs/FINAL_REQUIREMENTS_MATRIX_V4_BASELINE.md`
- `docs/FLUTTER_ANALYSIS_REMEDIATION.md`
- `docs/REGRESSION_TEST_REPORT.md`
- `docs/VERIFIED_BASELINE.md`
- `docs/schema_v9_additions.sql`
- `lib/features/retail/data/purchase_return_repository.dart`
- `lib/features/retail/data/purchase_return_schema.dart`
- `test/v9_integration_test.dart`
- `tools/verify_v9.py`

## Modified files
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ACCOUNTING_RECONCILIATION.md`
- `docs/ARCHITECTURE.md`
- `docs/BUSINESS_SCENARIOS_TESTS.md`
- `docs/CHANGELOG.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DELIVERY_REPORT.md`
- `docs/DYNAMIC_ENGINE.md`
- `docs/END_TO_END_TEST_MATRIX.md`
- `docs/FEATURE_PARITY_MATRIX.md`
- `docs/FILE_MANIFEST.tsv`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FINANCIAL_ACCEPTANCE_TESTS.md`
- `docs/FINANCIAL_ENGINE.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/SECURITY_REPORT.md`
- `docs/SECURITY_VALIDATION.md`
- `docs/TEST_REPORT.md`
- `docs/UI_SCREEN_INVENTORY.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `docs/UI_UX_DESIGN_SYSTEM.md`
- `docs/USER_GUIDE_AR.md`
- `lib/app.dart`
- `lib/core/constants/app_constants.dart`
- `lib/core/database/database_helper.dart`
- `lib/core/rbac/route_guard.dart`
- `lib/core/store/store_profile.dart`
- `lib/features/retail/data/backup_repository.dart`
- `lib/features/retail/data/journal_repository.dart`
- `lib/features/retail/data/reconciliation_repository.dart`
- `lib/features/retail/data/refund_repository.dart`
- `lib/features/retail/data/retail_repository.dart`
- `lib/features/retail/presentation/backup_screen.dart`
- `lib/features/retail/presentation/journal_screen.dart`
- `lib/features/retail/presentation/retail_screens.dart`
- `lib/modules/manager/data/repositories/product_repository.dart`
- `lib/modules/manager/data/repositories/purchase_repository.dart`
- `lib/modules/manager/data/repositories/supplier_payment_repository.dart`
- `lib/modules/manager/data/repositories/supplier_repository.dart`
- `lib/modules/manager/data/repositories/user_repository.dart`
- `lib/modules/manager/presentation/screens/purchase_detail_screen.dart`
- `lib/modules/manager/presentation/screens/purchases_screen.dart`
- `lib/modules/manager/presentation/screens/store_identity_screen.dart`
- `lib/shared/screens/first_run_wizard_screen.dart`
- `pubspec.yaml`
- `test/store_profile_test.dart`
- `tools/verify_v7.py`

---

## Historical V4 report (not current status)

# تقرير التسليم V4.0.0 — مصدر غير معتمد للإنتاج

- الملفات: 246؛ جديدة 19؛ معدلة 49؛ دون تغيير 178؛ محذوفة 0 مقارنة بـ V3. جميع مسارات الأصل (173) موجودة، دون إثبات تكافؤ تشغيلي.
- SHA-256 V3: `61d28749ff8d3a1919f38b30a2c7d671f28963772175515b777745ef8d1ceebb`؛ SHA-256 الأصل: `3b6623958fe5f99587dd6723480f8facb0cf7d1177cb84c7a97426d13aa381e2`.
- SQLite V8: 54 جدولًا (47 موروثة + 7 إضافية)، عمود تكلفة اختياري، فهرسان و3 triggers إضافية. لا تحويل للأرصدة التاريخية ولا حذف لجداولها. معرف التطبيق `com.toystore.toy_store_pos` واسم قاعدة البيانات `toy_store.db` محفوظان.
- 42/42 اختبار مضيف ناجح؛ Dart/Flutter/Android غير مشغلة. لا APK. لا سجل أخطاء بناء من الجهاز مرفق.
- دفتر أزواج قيود للحركات الجديدة مرتبط بنفس المعاملة؛ ليس دفتر أستاذ مع أرصدة افتتاحية أو قوائم مالية معتمدة. REAL التاريخي باقٍ. الدفعات اختيارية للمنتج قبل أول حركة، FEFO والمرتجع والإتلاف مربوطون؛ التسلسل ومرتجع الشراء غير منفذين. مولد متغيرات متعدد، تصميم مركزي جزئي، تشفير منطقي موروث مع توافق V8 غير مختبر على الجهاز.
- الموانع: المدفوعات المختلطة والجزئية والآجلة للعملاء، الضرائب والخصومات، العملات المتعددة، الترحيل المالي الشامل، RBAC الشامل، إعادة التصميم واللغة، اختبارات الجهاز. راجع FINAL_REQUIREMENTS_MATRIX.md وPRODUCTION_READINESS_REPORT.md.
- تحقق محلي: افتح نسخة مستقلة، شغّل `powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format`، لا تحذف الأصل أو تستبدل بيانات الإنتاج، واستخدم نفس مفتاح التوقيع عند التحديث بعد القبول.
- Manifest excludes itself to avoid circular hashing.

## الملفات الجديدة

- `docs/BUSINESS_SCENARIOS_TESTS.md`
- `docs/DATABASE_MIGRATION_VALIDATION.md`
- `docs/FINAL_ENGINEERING_COMPLETION_ORDER_AR.txt`
- `docs/FINAL_REQUIREMENTS_MATRIX.md`
- `docs/FINANCIAL_ACCEPTANCE_TESTS.md`
- `docs/PRODUCTION_READINESS_REPORT.md`
- `docs/SECURITY_VALIDATION.md`
- `docs/UI_SCREEN_INVENTORY.md`
- `docs/UI_UX_COMPLETION_REPORT.md`
- `docs/schema_v8_additions.sql`
- `lib/features/retail/data/accounting_schema.dart`
- `lib/features/retail/data/batch_repository.dart`
- `lib/features/retail/data/journal_repository.dart`
- `lib/features/retail/domain/journal_rules.dart`
- `lib/features/retail/domain/variant_matrix.dart`
- `lib/features/retail/presentation/batch_screen.dart`
- `lib/features/retail/presentation/journal_screen.dart`
- `test/v8_integration_test.dart`
- `tools/verify_v8.py`

## الملفات المعدلة

- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ACCOUNTING_RECONCILIATION.md`
- `docs/ARCHITECTURE.md`
- `docs/CHANGELOG.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DELIVERY_REPORT.md`
- `docs/DYNAMIC_ENGINE.md`
- `docs/END_TO_END_TEST_MATRIX.md`
- `docs/FEATURE_PARITY_MATRIX.md`
- `docs/FILE_MANIFEST.tsv`
- `docs/FINANCIAL_ENGINE.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REMAINING_ISSUES.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/SECURITY_REPORT.md`
- `docs/TEST_REPORT.md`
- `docs/UI_UX_DESIGN_SYSTEM.md`
- `docs/USER_GUIDE_AR.md`
- `lib/app.dart`
- `lib/core/constants/app_constants.dart`
- `lib/core/database/database_helper.dart`
- `lib/core/store/store_profile.dart`
- `lib/features/retail/data/backup_repository.dart`
- `lib/features/retail/data/inventory_count_repository.dart`
- `lib/features/retail/data/reconciliation_repository.dart`
- `lib/features/retail/data/refund_repository.dart`
- `lib/features/retail/data/retail_repository.dart`
- `lib/features/retail/presentation/backup_screen.dart`
- `lib/features/retail/presentation/retail_screens.dart`
- `lib/modules/manager/data/repositories/cashbox_repository.dart`
- `lib/modules/manager/data/repositories/expense_repository.dart`
- `lib/modules/manager/data/repositories/product_repository.dart`
- `lib/modules/manager/data/repositories/purchase_repository.dart`
- `lib/modules/manager/data/repositories/report_repository.dart`
- `lib/modules/manager/data/repositories/sale_repository.dart`
- `lib/modules/manager/data/repositories/supplier_payment_repository.dart`
- `lib/modules/manager/data/repositories/wallet_repository.dart`
- `lib/modules/manager/presentation/screens/purchase_detail_screen.dart`
- `lib/modules/manager/presentation/screens/purchase_form_screen.dart`
- `lib/modules/manager/presentation/screens/sales_screen.dart`
- `lib/modules/manager/presentation/screens/store_identity_screen.dart`
- `lib/modules/worker/presentation/screens/worker_my_sales_screen.dart`
- `lib/modules/worker/presentation/screens/worker_pos_screen.dart`
- `lib/shared/screens/role_selection_screen.dart`
- `pubspec.yaml`
- `test/store_profile_test.dart`

---

## السجل التاريخي السابق — ليس حالة V4

# تقرير التسليم V3.0.0 (+4) — مرشح تحقق هندسي، غير جاهز للإنتاج

تم تعديل نسخة مستقلة من أرشيف V2.0.0، دون إعادة إنشاء تطبيق أو حذف ملفات أصلية. راجعت تقارير V2 ومسارات المصدر التي تم تغييرها؛ لم أجر تدقيقًا تشغيليًا لكل ملف أو كل شاشة. لا نتائج بناء من جهاز المستخدم مرفقة في أمر V3، ولا Flutter/Dart/Android SDK متاح هنا.

- عدد الملفات: 227؛ جديدة 17؛ معدلة 37؛ غير معدلة 173؛ محذوفة 0 مقارنة بـ V2 (210 ملفًا). كل مسارات الأصل (173) موجودة. لا إثبات تكافؤ سلوكي كامل.
- SQLite V7: 47 جدولًا (45 موروثة و2 إضافية)؛ عمودان في inventory_count_items؛ 4 فهارس إضافية. لا حذف أو تحديث للأرصدة التاريخية في DDL V7.
- نتائج المضيف: 31/31 (19 موروثة + 12 جديدة) على Python 3.13.5 / SQLite 3.46.1. تنفيذ DDL واستعلامات المطابقة فعليًا؛ الجرد والسلال والنسخ معاملات مرجعية وليست تشغيل مستودعات Dart. اختبار تشفير مستقل في Python. اختبارا Dart للتشفير مكتوبان غير منفذين. لا APK.
- SHA-256 V2: `2d7af9376137081a883c0df521a33f50c005ddde0b9057ffe57ab95456504d75`
- SHA-256 الأصل: `3b6623958fe5f99587dd6723480f8facb0cf7d1177cb84c7a97426d13aa381e2`

## ما تم دمجه

| المجال | التغيير الفعلي | ما بقي |
|---|---|---|
| الحقول والمنتجات | حفظ ذري وإلزام، سجل قبل/بعد، اختيار متعدد، وراثة المتغير | توليد شبكة المتغيرات، كل قواعد النشاط، تصدير متقدم |
| الجرد | جداول أصلية، عد كامل/تصنيفي، رفض تغيّر المخزون، حركة وتدقيق ذري | صلاحية ودفعات وتسلسل وتالف وقيد تكلفة |
| POS | سلال محفوظة لكل مستخدم؛ إغلاق ذري عند البيع | لا حجز مخزون؛ لا دفع مختلط أو آجل أو ضريبة؛ لا حذف السلة من الواجهة |
| المال | مطابقة فعلية للقراءة فقط؛ منع مصروف/سحب غير صالح ورصيد سالب | REAL باقٍ؛ ترحيل موحد وقيد مزدوج غير مكتمل |
| الأمان | حراسة كتابة إضافية؛ سجل تدقيق؛ 5 محاولات لكل اسم/5 دقائق؛ جلسة 24 ساعة | لا RBAC شامل أو تدقيق أمني مستقل |
| النسخ | AES-GCM-256، مواءمة V6 المنطقية، نسخة أمان مشفرة | Dart والجهاز لم يختبرا؛ الأصول الخارجية ناقصة؛ النسخة الفيزيائية السابقة للترحيل غير مشفرة |
| UX | شاشات مرتبطة بالخدمات للجرد والمطابقة وتاريخ الحقول وسلال POS | لا إعادة تصميم جميع الشاشات أو الإنجليزية الكاملة |

راجع `REQUIREMENTS_CLOSURE_MATRIX.md` و`FEATURE_PARITY_MATRIX.md` و`END_TO_END_TEST_MATRIX.md` و`REMAINING_ISSUES.md` و`RELEASE_READINESS_CHECKLIST.md`. لا تعتمد هذا الإصدار للتوزيع التجاري قبل إغلاق الموانع. لا تغير اسم الحزمة `com.toystore.toy_store_pos` أو قاعدة البيانات `toy_store.db` أو توقيع التطبيق.

## الفحص المحلي

```powershell
$zip = "$env:USERPROFILE\Downloads\Universal_Dynamic_Retail_POS_V3.0.0_Source.zip"
$dest = "$env:USERPROFILE\StudioProjects\universal_retail_v300"
if (Test-Path $dest) { throw 'Destination already exists' }
Expand-Archive -LiteralPath $zip -DestinationPath $dest
Set-Location $dest
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format
```

الاختبارات الاختيارية على المضيف: `-HostTests` بعد توفر Python وcryptography (مكتبة Python، ليست مكتبة Dart). لا حذف التطبيق الأصلي ولا ترحيل بيانات حقيقية قبل اختبار قاعدة اصطناعية. راجع `verification_logs` عند الفشل. عند دمج Git استخدم فرعًا مستقلًا، افحص diff، لا ترفع مفاتيح أو أسرار أو ملفات build أو local.properties. لا تعدل الأرشيف الأصلي.

## الملفات الجديدة (17)
- `docs/ACCOUNTING_RECONCILIATION.md`
- `docs/END_TO_END_TEST_MATRIX.md`
- `docs/MASTER_ENGINEERING_CLOSURE_ORDER_AR.txt`
- `docs/RELEASE_READINESS_CHECKLIST.md`
- `docs/REQUIREMENTS_CLOSURE_MATRIX.md`
- `docs/UI_UX_DESIGN_SYSTEM.md`
- `docs/schema_v7_additions.sql`
- `lib/core/auth/login_throttle.dart`
- `lib/features/retail/data/closure_schema.dart`
- `lib/features/retail/data/held_cart_repository.dart`
- `lib/features/retail/data/inventory_count_repository.dart`
- `lib/features/retail/data/reconciliation_repository.dart`
- `lib/features/retail/domain/backup_cipher.dart`
- `lib/features/retail/presentation/inventory_count_screen.dart`
- `lib/features/retail/presentation/reconciliation_screen.dart`
- `test/backup_cipher_test.dart`
- `tools/verify_v7.py`

## الملفات المعدلة (37)
- `README.md`
- `VERIFY_AND_BUILD.ps1`
- `docs/ARCHITECTURE.md`
- `docs/CHANGELOG.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DELIVERY_REPORT.md`
- `docs/DYNAMIC_ENGINE.md`
- `docs/FEATURE_PARITY_MATRIX.md`
- `docs/FILE_MANIFEST.tsv`
- `docs/FINANCIAL_ENGINE.md`
- `docs/HOST_TEST_LOG.txt`
- `docs/MIGRATION_AND_BACKUP.md`
- `docs/REMAINING_ISSUES.md`
- `docs/SECURITY_REPORT.md`
- `docs/TEST_REPORT.md`
- `docs/USER_GUIDE_AR.md`
- `lib/core/auth/auth_service.dart`
- `lib/core/auth/session_manager.dart`
- `lib/core/constants/app_constants.dart`
- `lib/core/database/database_helper.dart`
- `lib/core/rbac/auth/auth_service.dart`
- `lib/core/rbac/permission.dart`
- `lib/features/retail/data/backup_repository.dart`
- `lib/features/retail/data/retail_repository.dart`
- `lib/features/retail/presentation/backup_screen.dart`
- `lib/features/retail/presentation/retail_screens.dart`
- `lib/modules/manager/data/repositories/attendance_repository.dart`
- `lib/modules/manager/data/repositories/cashbox_repository.dart`
- `lib/modules/manager/data/repositories/expense_repository.dart`
- `lib/modules/manager/data/repositories/product_repository.dart`
- `lib/modules/manager/data/repositories/sale_repository.dart`
- `lib/modules/manager/data/repositories/wallet_repository.dart`
- `lib/modules/manager/presentation/screens/expenses_screen.dart`
- `lib/modules/manager/presentation/screens/products_screen.dart`
- `lib/modules/worker/presentation/screens/worker_expenses_screen.dart`
- `lib/modules/worker/presentation/screens/worker_pos_screen.dart`
- `pubspec.yaml`

## المحذوفة
لا يوجد.

## Final path comparison
263 files, 3 new, 56 modified (including manifest regenerated), 0 removed. Original test files and all DDL/platform files byte-identical. Counts do not certify functionality.
