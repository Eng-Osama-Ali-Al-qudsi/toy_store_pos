# V9.1.0 — حالة الإغلاق

| Order | Requirement | Files / service | Permission | Data | Verification | Status | Remaining |
|---|---|---|---|---|---|---|---|
| 01 | نطاق الإصدار | V9.1 source, same engine | Existing gates | V11 | Scope/byte comparison | PARTIALLY_IMPLEMENTED | Full UX closure not achieved. |
| 02 | اعتماد المصدر | app.dart; RetailDesign.scaleTheme | Existing | No DDL | V9 312 hashes; scale test pending | PARTIALLY_IMPLEMENTED | No V9 local verification transcript. |
| 03 | الصور المرجعية | Home, DisplayPreferences, StoreIdentity, attendance | Existing | Existing settings | Source defects addressed; no visual comparison | PARTIALLY_IMPLEMENTED | Reference designs not all recreated. |
| 04 | فلسفة التصميم | RetailMetricBanner, RetailTrend, AppearancePicker | Existing | Read-only UI | Source only | PARTIALLY_IMPLEMENTED | Not global visual transformation. |
| 05 | Design System | RetailDesign / app.dart / RetailShell | Existing | No new storage | Theme test pending | PARTIALLY_IMPLEMENTED | Legacy widgets not all standardized. |
| 06 | التباين والخط | app.dart + chips/segments; explicit labels | Existing | StoreProfile | New Dart contrast/scale tests pending | IMPLEMENTED_UNVERIFIED | Targeted fix; all explicit styles unverified. |
| 07 | استوديو المظهر | AppearancePicker; StoreIdentityScreen; StoreProvider.save | Manager | store_settings | Inherited receipt test + new scale test pending | PARTIALLY_IMPLEMENTED | No favorites/recent/full live app preview. |
| 08 | المستخدم والجلسة | SessionManager; both AuthService; UsersScreen | Account auth / manager log | SecureStorage + audit_logs | New attribution test prepared | PARTIALLY_IMPLEMENTED | No remote revoke, unified login or comprehensive active-session tracking. |
| 09 | الحضور | AttendanceRepository; worker/manager screens | Own checkIn/out; manager policy | attendance, store_settings | Host SQL fixture 9 hours PASS; Dart service test pending | IMPLEMENTED_UNVERIFIED | Manual review needed after crash; overnight allocation by start date. |
| 10 | نسب المعاملات | SaleRepository; RetailRepository.audit; UserRepository.activitySql | Current actor / manager report | sales.sold_by, audit_logs | Actual SQL PASS; new Dart credit/actor test pending | PARTIALLY_IMPLEMENTED | Not all legacy operations have session-linked audit. |
| 11 | إدارة المستخدمين | UsersScreen, UserRepository | Manager | users, attendance, sales, audit_logs | Actual activity SQL PASS | PARTIALLY_IMPLEMENTED | Full detail and session revocation absent. |
| 12 | العملاء والآجل للعامل | WorkerMore, CustomerCredit, WorkerPos; CreditRepository | Explicit view/create/collect grants | Existing credit V10 / sales / stock / journal | Actual Dart 10k scenario prepared | PARTIALLY_IMPLEMENTED | Worker add/edit and statement sharing not completed. |
| 13 | لوحة التحكم | HomeScreen, RetailTrend, ReportRepository | Existing manager | Actual sales report rows | Source only | PARTIALLY_IMPLEMENTED | Not all requested charts/indicators. |
| 14 | POS | WorkerPos preselection + existing checkout | createSale + credit gates | Existing cart/sale/credit | Dart scenario pending | PARTIALLY_IMPLEMENTED | Full product/cart redesign not complete. |
| 15 | المحافظ | WalletsScreen and existing WalletRepository | Existing | wallets | Source only | PARTIALLY_IMPLEMENTED | No new transfers/detail redesign. |
| 16 | الخزنة | CashboxScreen and existing repository | Existing | cashbox_transactions | Source only | PARTIALLY_IMPLEMENTED | Full period reports and matching UI not new. |
| 17 | المصروفات | ExpensesScreen and existing ExpenseRepository | Existing | expenses | Source only | PARTIALLY_IMPLEMENTED | No new category chart/attachments. |
| 18 | التقارير | ReportsScreen, HomeScreen, UserRepository | Existing / manager analytics | Existing report sources | Actual user SQL PASS | PARTIALLY_IMPLEMENTED | Not every report or print/export redesigned. |
| 19 | التنقل | RetailShell, app.dart | Existing routes | None | Existing V8 widget test pending rerun | PARTIALLY_IMPLEMENTED | Material active animation, not full custom bar. |
| 20 | الحركات | RetailDesign.motion / role / reports / shell | Existing | None | Source only | PARTIALLY_IMPLEMENTED | No full app-wide motion/haptics. |
| 21 | الأيقونة | Android mipmaps, adaptive XML, Flutter splash | None | Bundled assets | PNG dimensions/XML TESTED_PASS | IMPLEMENTED_UNVERIFIED | Device mask and Gradle not tested. |
| 22 | جميع الشاشات | COMPLETE_SCREEN_INVENTORY.md | Existing / new grants | Existing | Per-file source diff | PARTIALLY_IMPLEMENTED | No full visual/function verification. |
| 23 | تجربة إدارة المتجر | Customer/attendance/finance paths above | Existing | V11 | Source only | PARTIALLY_IMPLEMENTED | All workflows not completed or tested. |
| 24 | أحجام الشاشات | RetailWorkspace / scrollable list / shell | None | None | Source only | PARTIALLY_IMPLEMENTED | 320–1024 rendered matrix pending. |
| 25 | اللغة والوصول | RetailLabel / picker / font helpers | None | Existing | Source only | PARTIALLY_IMPLEMENTED | Full English and screen-reader coverage absent. |
| 26 | الأداء والاستقرار | Reduced motion / scrollables / mounted checks | Existing | SQLite | Host suite | PARTIALLY_IMPLEMENTED | Profiling and async race/device tests pending. |
| 27 | حماية البيانات | V11 DDL unchanged; existing backup | Existing manager | All prior tables | Protected bytes + host tests PASS | PARTIALLY_IMPLEMENTED | Production Android restore unverified. |
| 28 | قبول Android | ANDROID_RUNTIME_TEST_REPORT.md | Existing | Isolated test store | No SDK / not run | NOT_IMPLEMENTED | No actual Android acceptance. |
| 29 | الاختبارات الآلية | test/v91_experience_test.dart; tools/verify_release_v910.py | Fixture actors | Test SQLite only | 73 host PASS; 58 expected Flutter unrun | PARTIALLY_IMPLEMENTED | No golden/full UI integration execution. |
| 30 | مصفوفة الشاشات | COMPLETE_SCREEN_INVENTORY.md | Documented only | Existing | Source comparison | PARTIALLY_IMPLEMENTED | No every-button runtime evidence. |
| 31 | حزمة واحدة | Full source ZIP, no patches | None | None | Archive CRC/hash verification | TESTED_PASS | Packaging only; not functional acceptance. |
| 32 | التوثيق | docs/ + VERIFY_AND_BUILD.ps1 | None | None | Source reports present | PARTIALLY_IMPLEMENTED | No runtime evidence invented. |
| 33 | الأمر التنفيذي | Full source with actual changes | Existing/new explicit grants | V11 | Host tests and source preservation | PARTIALLY_IMPLEMENTED | Full commercial/visual closure not achieved. |

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
| ID | Requirement | Screen/source/service | Permission | Data | Test/evidence | Status | Remaining |
|---|---|---|---|---|---|---|---|
| V9-01 | screen improvements | inventory and screen-by-screen report; existing services | existing | existing | source diff only | PARTIALLY_IMPLEMENTED | full redesign all screens |
| V9-02 | adaptive contrast and font | StoreIdentityScreen, StoreProfile, app.dart | manager save | store_settings | v9_presentation_test not run | IMPLEMENTED_UNVERIFIED | legacy fixed styling and device |
| V9-03 | dashboard/menu preview | DisplayPreferencesScreen, StoreProvider | manager | store_settings | inherited widget not rerun | IMPLEMENTED_UNVERIFIED | safe optional scope remains two sections |
| V9-04 | onboarding appearance checkpoint | FirstRunWizardScreen, SetupDraft | first run | secure storage | new test not run | IMPLEMENTED_UNVERIFIED | complete wizard partial |
| V9-05 | receipt terms and template | StoreIdentityScreen, StoreProvider, ReceiptPresentation | manager | store_settings, sales | new integration not run | IMPLEMENTED_UNVERIFIED | full designer partial |
| V9-06 | PDF output | receipt preview, existing sales/POS | invoice read & ownership | sale snapshots | source only | IMPLEMENTED_UNVERIFIED | plugin, print, A4, vouchers |
| V9-07 | V11 DDL preservation | DatabaseHelper, receiptSchemaV11 | migration | sales | actual SQLite fixture preservation | TESTED_PASS | Android migration pending |
| V9-08 | V11 encrypted backup | RetailBackupRepository | manager gate inherited | schema/managed PNG | source and new integration unrun | IMPLEMENTED_UNVERIFIED | actual restore |
| V9-09 | complete bilingual/accessibility | RetailDesign, RetailLabel | n/a | locale settings | widget test unrun | PARTIALLY_IMPLEMENTED | complete coverage |
| V9-10 | historical accounting, opening/FX | inherited journal | existing | V10 financial tables | unchanged, no new runtime | PARTIALLY_IMPLEMENTED | complete accounting and FX |
| V9-11 | serial/warranty, per-lot count | inventory | existing | unchanged | none | NOT_IMPLEMENTED | new workflows |
| V9-12 | XLSX | inherited CSV | manager | existing | unchanged | NOT_IMPLEMENTED | XLSX |
| V9-13 | full RBAC | existing guards | role and permission | existing | inherited tests not rerun | PARTIALLY_IMPLEMENTED | exhaustive coverage |
| V9-14 | host regression | tools/verify_*.py | local | fixture | 69/69 actual host checks | TESTED_PASS | no Dart evidence |
| V9-15 | Flutter/device/build | VERIFY_AND_BUILD.ps1 | operator | test environment | not executed | IMPLEMENTED_UNVERIFIED | run 54 expected tests, strict analyzer and APK |


---
## Historical record (superseded where applicable)

# V8 closure matrix — current source scope
| ID | Requirement | Screen/source/service | Permission | Persistence | Acceptance/evidence | Status | Remaining |
|---|---|---|---|---|---|---|---|
| 01 | corrected baseline test | test/v7_receipt_widget_test.dart | n/a | none | operator 44 pass, exact bytes | TESTED_PASS | V8 rerun pending |
| 02 | responsive navigation/login | RetailShell, dashboards, role/login screens | existing routes | none | v8_experience_test widget not run | IMPLEMENTED_UNVERIFIED | device matrix |
| 03 | font control | StoreIdentityScreen / StoreProfile / StoreProvider.save | manager | store_settings | v8_experience_test not run | IMPLEMENTED_UNVERIFIED | fixed-size legacy widgets |
| 04 | setup checkpoint | FirstRunWizardScreen / SetupDraft | first-run route | secure storage | v8_experience_test not run | IMPLEMENTED_UNVERIFIED | unsaved current edits, full UX |
| 05 | first manager + unit/wallet | wizard / AuthService.postFirstManager | no existing manager | users, store_settings, retail_units, wallets, audit_logs | actual Dart test written, host fixture passed | IMPLEMENTED_UNVERIFIED | full payment and fields configuration |
| 06 | PDF sharing | WorkerPosScreen / Printing.sharePdf | existing sale route | existing PDF | source only | IMPLEMENTED_UNVERIFIED | actual plugin test, designer and snapshots |
| 07 | financial closure | existing journal/credit/refund | existing manager gates | V10 | previous baseline, unchanged | PARTIALLY_IMPLEMENTED | historical and FX |
| 08 | stock serial/warranty | existing inventory/batch | existing | V10 | none for serials | NOT_IMPLEMENTED | serial and warranty |
| 09 | XLSX | existing CSV center | manager | products | CSV baseline only | NOT_IMPLEMENTED | XLSX and linked import |
| 10 | release signing | android/app/build.gradle | external operator | external keystore | source check, no Gradle run | IMPLEMENTED_UNVERIFIED | certificate/build/device |
| 11 | full RBAC | existing service guards | manager/worker | users/audit | inherited tests | PARTIALLY_IMPLEMENTED | exhaustive checks |
| 12 | all screen redesign and business flows | inventory | existing | V10 | not run | PARTIALLY_IMPLEMENTED | device/English/full redesign |
| 13 | host/schema preservation | tools/verify_*.py | local | V10 | 66 actual host passes | TESTED_PASS | no device evidence |

---
## Historical record (superseded where applicable)

# V7.0.1 stabilization status
| Requirement | Source / evidence | Status |
|---|---|---|
| V7.0.0 strict analyze and APK debug | supplied actual operator logs, VERIFIED_V700_BASELINE.md | TESTED_PASS |
| V7.0.0 receipt editor test | test/v7_receipt_widget_test.dart:24; missing element | TESTED_FAIL |
| V7.0.1 stable keys, scroll-back, preview/reset/cancel/reopen | StoreIdentityScreen, same test, provider save boundary | IMPLEMENTED_UNVERIFIED |
| V7.0.1 schema/service preservation and host checks | 63 executed host tests and per-file diff | TESTED_PASS |
| V7.0.1 Flutter analyze / focused test / full 44 / APK | VERIFY_AND_BUILD.ps1; not run here | IMPLEMENTED_UNVERIFIED |
| Remaining full accounting, customization, redesign, RBAC, device migration/signing | REMAINING_ISSUES.md; inherited limits | PARTIALLY_IMPLEMENTED |

Prior V7 matrix below describes original implementation; its unrun labels refer to that delivery before receipt of operator logs. V7 integration/unit cases outside the single failed widget case passed according to the supplied suite; this does not certify all related workflows. No new business functionality in patch.

---

## Historical record — superseded where applicable

# V7 closure matrix
Only named test scope may be TESTED_PASS. No production approval. Earlier matrices remain historical; this matrix supersedes outdated status statements.

| ID | Requirement | Source | Screen | Service | Permission | DB | Test | Status | Remaining |
|---|---|---|---|---|---|---|---|---|---|
| 01 | V6 preservation / dependency lock | DatabaseHelper, pubspec.lock, analysis_options.yaml | all | same existing services | existing | V9+V10 | host migration + exact file compare | TESTED_PASS | source/schema preservation only |
| 02a | Credit/deposit invoice + due date | sale_repository.dart; credit_repository.dart | WorkerPosScreen (manager route) | postSale / validateNew / open | manager; createSale | sales, payments, customer_debts, retail_credit_terms, journals | v7_credit_integration_test | IMPLEMENTED_UNVERIFIED | device and Dart execution pending |
| 02b | Limits, partial receipts, account ledger, overdue | credit_repository.dart; customer_repository.dart | CustomerCreditScreen; ReportsScreen; HomeScreen | postLimit / postCollection / history / report | manager | retail_credit_limits/receipts, customers, cashbox/wallet, journals | v7_credit_integration_test | IMPLEMENTED_UNVERIFIED | legacy mismatches rejected; no printable standalone voucher |
| 02c | Credit return and overpayment/duplicate rollback | refund_repository.dart; credit_repository.dart | RefundScreen | postRefund / allocateRefund | manager | returns, retail_refunds, credit allocations, inventory, journals | v7_credit_integration_test | IMPLEMENTED_UNVERIFIED | actual services not executed here |
| 02d | Exact receivable and overdue query / uniqueness | credit_repository.dart; credit_schema.dart | reports | balanceSql / reportSql | manager | V10 terms/receipts/allocations | verify_release_v700.py (fixture SQL) | TESTED_PASS | not Dart service test |
| 03a | Journal / account movements / customer account | journal_rules.dart; journal_repository.dart | JournalScreen; CustomerCreditScreen | post / history | manager | retail_journals, pairs | prior baseline, new tests unrun | PARTIALLY_IMPLEMENTED | no opening balances/full chart/financial statements |
| 03b | Opening balances / full trial balance / balance sheet / close periods | reconciliation_repository.dart | ReconciliationScreen; TrialMovementScreen | diagnostic only | manager | old REAL + journal | no full acceptance | NOT_IMPLEMENTED | legacy reconciliation and safe mapping required |
| 03c | Supplier debt, purchases, purchase refunds, count journal | purchase repositories, inventory_count_repository.dart | purchase/supplier/count screens | V6 services | existing checks | V6 tables | V6 tests, V7 unrun | PARTIALLY_IMPLEMENTED | cash purchase return/full close incomplete |
| 03d | Profit, income, period and shift closure | report_repository.dart | reports/business days | existing reports | manager | sales, journal, business_days | no full accounting acceptance | PARTIALLY_IMPLEMENTED | no certified full statements/closing |
| 04a | Partial and mixed payments | sale_repository.dart; credit_repository.dart | POS, customer account | postSale / postCollection | manager credit | payments, cashbox, wallets | V7 tests unrun | PARTIALLY_IMPLEMENTED | cash + one wallet initially; later receipts separate; multi-wallet checkout incomplete |
| 04b | Multi currency, FX, per-currency cash accounts | credit_repository.dart | no FX UI | currency guard only | manager | YER scale 2 | grouped query only | NOT_IMPLEMENTED | do not relabel old money |
| 05a | Serials and warranty | none | none | none | not added | none | not executed | NOT_IMPLEMENTED | five-serial acceptance pending |
| 05b | Batches, expiry, loss/return/count | batch_repository.dart; inventory_count_repository.dart | BatchScreen, count | existing services | existing checks | retail_batches etc | V6 tests | PARTIALLY_IMPLEMENTED | per-lot count and lost/serial flows incomplete |
| 06a | CSV / validation / dynamic field import | catalog transfer feature | CatalogTransferScreen | existing catalog import | manager | products, field values | V6 tests | PARTIALLY_IMPLEMENTED | create-only; no XLSX/variants/units import |
| 06b | Excel XLSX direct and advanced mapping | none | none | none | none | none | not executed | NOT_IMPLEMENTED | no dependency change |
| 07 | All screens responsive redesigned | COMPLETE_SCREEN_INVENTORY.md | new customer account, modified checkout, sale/report/settings | shared RetailWorkspace | existing | existing | receipt widget unrun | PARTIALLY_IMPLEMENTED | full redesign/EN/LTR/accessibility across all screens pending |
| 08 | Customization | store_profile.dart; store_identity_screen.dart | StoreIdentityScreen; DisplayPreferencesScreen | StoreProvider.save | manager | store_settings | unit/widget unrun | PARTIALLY_IMPLEMENTED | footer and receivable card added; full customization not closed |
| 09 | Onboarding resume / payment and unit setup | existing setup wizard | setup wizard | existing service | existing | store_settings | V6 tests | PARTIALLY_IMPLEMENTED | V6 four steps retained; resume persistence not added |
| 10 | Invoice printing / message | worker_pos_screen.dart; worker_my_sales_screen.dart; sales_screen.dart | identity editor and receipt PDF | profile + existing PDF | existing | sales snapshot; receipt_footer | V7 unit/widget unrun | PARTIALLY_IMPLEMENTED | message preview; existing receipt formats, no full layout editor or logo snapshot |
| 11 | RBAC, session, audit | credit_repository.dart; customer_repository.dart | all new flows | transaction gates | manager | audit_logs, users | V7 role denial test unrun | PARTIALLY_IMPLEMENTED | full service inventory/delegation incomplete |
| 12 | Backup V10 and legacy compatibility | backup_repository.dart | RetailBackupScreen | export / inspect / restore | manager | all schema tables, managed assets | v7_credit_integration_test backup case | IMPLEMENTED_UNVERIFIED | actual V10 cipher/restore on Dart pending |
| 12b | V7 Flutter analyzer/test/APK | VERIFY_AND_BUILD.ps1 | all | toolchain | local developer | none | not run | IMPLEMENTED_UNVERIFIED | 44 Dart tests expected; no SDK on host |
| 12c | all business/device scenarios | BUSINESS_ACCEPTANCE_TESTS.md | all | all | all | all | no device test | PARTIALLY_IMPLEMENTED | only V6 baseline verified and V7 SQL fixture |
