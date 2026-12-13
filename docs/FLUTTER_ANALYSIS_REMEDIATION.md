# V7.0.1 — current verification
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.
See VERIFIED_V700_BASELINE.md and STABILIZATION_V701.md. 44 declared tests preserved; 43 tests other than the repaired widget test are unchanged. The lockfile, analyzer rules and native config are byte-identical to V7.0.0. No SDK upgrade, no APK.

---

## Historical record — superseded where applicable

# V7 analyzer status
V6 strict analyzer exit 0 verified by user log. V7 source changed; cannot inherit result. No rules disabled; execute strict analyzer on V7 using supplied script. No local Flutter SDK.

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

# V5.0.0 — validation result

- Host Python 3.13.5 / SQLite 3.46.1: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` → 55/55 PASS, including all 52 inherited host checks; see `HOST_TEST_LOG.txt`. Inherited tests emit ResourceWarning for unclosed synthetic DB handles; no failures. 3 new tests run SQL literally extracted from actual Dart repositories against synthetic rows: sales totals and profit excluding refunded tax, two-tender listing without duplication, prospective journal period tax and stock adjustment. These tests do not execute Dart transaction code.
- All seven inherited Dart test files (25 test cases) byte-identical to V4.1.1. Six new tests in `test/v5_checkout_integration_test.dart` execute domain rules, production `SaleRepository.postSale` and `RefundRepository.postRefund` in FFI transactions, refund rollback, authorization/oversell rollback, production inventory count posting, and stored menu order. 31 total cases expected; none run for V5 in this environment. Do not equate code-written with passed.
- Flutter/Dart/Android SDK/PowerShell unavailable here. V5 analyze, format, test, APK, integration on actual Android, UI acceptance, performance and signing not run. Run `VERIFY_AND_BUILD.ps1` locally. Previous V4.1.1 success is operator evidence only.
- No existing file removed; inherited schema and migration files, DB helper, all prior tests, analyzer config, Android/iOS files byte-identical. No new schema/table or conversion. Version 5.0.0+8, DB 9, 55 tables, application ID and DB name unchanged.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — Stabilization and analysis remediation

**Source fixes, not a new analyzer result.** Latest operator evidence is V4.1.0 (2026-12-13). Strict analyze exited 1: 161 diagnostics, 154 info, 7 warnings, 0 errors. All reported locations are mapped in `ANALYZER_DIAGNOSTIC_MAP.tsv` (original line/column numbers). Every diagnostic category was addressed in the source. No analyzer exclusions, ignore comments or warning suppression added. Actual analyzer result for V4.1.1 is pending.

| Rule | V4.1.0 count | Source remediation |
|---|---:|---|
| `prefer_const_constructors` | 90 | Use const at reported constructor, or inherit const context from enclosing PDF decoration; no style/value changes. |
| `use_build_context_synchronously` | 23 | Guard the actual BuildContext after await; retain State guard for State access; capture messenger before dialog pop where needed. |
| `deprecated_member_use` | 22 | Use RadioGroup for selection callbacks, SwitchListTile.activeThumbColor, or pw.TableHelper.fromTextArray as appropriate. |
| `unnecessary_string_interpolations` | 11 | Use already formatted String expression directly. |
| `prefer_final_fields` | 3 | Make non-reassigned field final; remove unreferenced sync status field instead where applicable. |
| `curly_braces_in_flow_control_structures` | 2 | Add braces without changing condition or execution order. |
| `unused_local_variable` | 2 | Remove only unused local variable. |
| `unused_element` | 2 | Remove only unused private helper. |
| `unused_import` | 2 | Remove only unused import. |
| `prefer_interpolation_to_compose_strings` | 1 | Interpolate fraction before same zero padding and substring; identical money calculation. |
| `unnecessary_to_list_in_spreads` | 1 | Spread iterable directly. |
| `unused_field` | 1 | Remove unread private sync status variable; sync flow unchanged. |
| `prefer_const_declarations` | 1 | Use const for existing immutable test fixture; keep assertions. |

All 28 reported Dart files were modified; no Dart source file was deleted. The five nested PDF constructor diagnostics are addressed by placing their enclosing BoxDecoration in a const context, rather than introducing redundant nested const keywords. Additional guards protect setState after asynchronous loaders in expenses, users, wallets, and password change. These changes do not modify transaction rules.

The worker and manager theme/language radio groups keep the same values, labels and providers. `settings_radio_regression_test.dart` exercises the worker settings widget and persistence; written, not run. Other existing widget tests and all integration tests are retained.

No Flutter/Dart toolchain is installed in this environment and the SDK host DNS lookup failed; no new analyzer, Dart formatter, widget test or APK result is claimed. Use Flutter 3.47.2 / Dart 3.13.2, the known operator baseline. Run `VERIFY_AND_BUILD.ps1 -Format` and inspect analyzer diagnostics before claiming zero issues.

---

## Historical V4.1.0 record — superseded where applicable

# Flutter analysis remediation — source changes, not analyzer results

V4 log is the wrong project; V3 output lacks diagnostics. Therefore no exact baseline list exists. Source-level repairs:

| Category | Actual remediation | Evidence |
|---|---|---|
| deprecated_member_use | 9 existing DropdownButtonFormField `value` parameters changed to `initialValue` (supported by reported modern Flutter); new fields use same API. | Source diff, Flutter pending |
| unreachable_switch_default | removed redundant permissive default from exhaustive `ScreenType` switch in `RouteGuard`. | Source diff, Flutter pending |
| use_build_context_synchronously / setState after dispose | `PurchaseDetailScreen`: mounted check after dialog, guard load and result, error/retry, safe async state changes. `StoreCategoriesScreen`: check mounted before touching disposed controller after await. | Source diff, Flutter pending |
| prefer_const / final / unused / interpolation / braces and other diagnostics | not exhaustively corrected; exact analyzer output unavailable. | NOT VERIFIED |
| analyzer configuration | `analysis_options.yaml` byte-identical; no ignores added. Strict `--fatal-infos --fatal-warnings` in local script, rather than previous `--no-fatal-infos`. | Source comparison |

No Dart format/analyze run: SDK unavailable. Do not report zero. Capture complete logs from correct project with the root/version-gated script. Inspect all new diagnostics, including test files; fix without blanket suppression. SDK version reported by user is not directly present in their transcript. Dropdown `initialValue` assumes Flutter 3.35+; maintain modern baseline.
