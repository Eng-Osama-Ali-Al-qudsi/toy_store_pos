# V7.0.1 — targeted stabilization / 7.0.1+11
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.

## Root cause and fix
The old test used widgetWithText then scrolled to the reset button and read tester.widget<TextField>(field) directly; the lazily built ListView need not retain the field in its active element tree. Production editor already uses state-owned controllers, a draft StoreProfile and setState for edits/reset; only explicit Save calls StoreProvider.save. Cancel pops the route. No business behavior change required. Added stable keys for list, receipt field, receipt preview Text, reset and cancel. Existing reset callback and persistence boundary unchanged.

The repaired **same named test** now opens the actual editor on a pushed route, uses a provider spy with a non-default stored footer, checks the initial field, edits it, explicitly checks the keyed preview Text (not editable text), resets, scrolls upward before rereading the field, checks the default preview separately, checks zero save calls and full original settings including the global profile, taps actual Cancel, confirms the route is gone, reopens and checks original field/preview. The spy verifies the save boundary; it does not itself perform disk I/O. The existing real backup and credit integration tests are unchanged. No skip/ignore/test removal. 44 declared Dart tests retained. Other tests are byte-identical to V7.0.0.

## Scope
Only StoreIdentityScreen stable keys, its test, application version/build number, verify script, two inherited version assertions (accept the patch release without dropping checks), docs and manifest. No changes to financial/inventory repositories, database V10 DDL/migrations, app ID, DB name, dependencies, native config, analyzer rules or other UI flows. No new commercial features. `VERIFY_AND_BUILD.ps1` now verifies 7.0.1+11 and runs the focused widget test as a separate logged gate as well as the complete suite and debug build. Each stage's exit code remains recorded. A source build or host SQL check is not a substitute for a Flutter runtime result.

## Acceptance
- Focused test, full strict analysis, 44/44 Flutter tests and debug APK: pending real local execution.
- Host SQL/source: 63/63 pass, unchanged functional checks.
- Source diff / manifest: see DELIVERY_REPORT and FILE_MANIFEST.tsv.
- Android migration, device UI and production signing: not verified. No APK supplied.
