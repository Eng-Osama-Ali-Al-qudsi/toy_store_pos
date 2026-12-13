# V7.0.0 verified baseline — actual operator evidence, not V7.0.1 results
V7.0.0 operator evidence (2026-12-13 03:18:03): pub get and strict analyzer exit 0, No issues found; test exit 1 with 43 passed / 1 failed; debug APK exit 0. V7.0.1 host: 63/63 Python/SQLite checks executed and passed. V7.0.1 Flutter analyze, focused widget test, full 44-case suite and APK build are NOT RUN here (Flutter/Dart/Android SDK unavailable). No commercial approval.

All nine archived files were inspected; original archive integrity and its 291 manifest entries were independently checked. The resolved `pubspec.lock` is byte-identical to the V7 source and retained unchanged. The aggregate transcript and archived verification.txt are byte-identical. Flutter 3.47.2 / Dart 3.13.2 / SDK 36.1.0 / Java 21 / Gradle 8.14.0 / AGP 8.11.1 / Kotlin 2.2.20; FFI 2.3.5 / sqlite3 2.9.4. Existing Windows desktop C++ workload warning and native toolchain future compatibility / Java 8 warnings are separate from strict Flutter analysis. No dependency/toolchain upgrade.

The sole failing test: `test/v7_receipt_widget_test.dart:24:19`, `identity editor previews and resets receipt footer without persisting draft`; `Iterable.single` -> `WidgetController.widget` -> `Bad state: No element`. This proves no matching widget was present for the read. Source inspection shows that the field finder is reused immediately after scrolling to reset, without scrolling back. ListView lazy child eviction is the supported root-cause diagnosis; the trace alone does not prove a production UI or data failure. No failed accounting test is identified in the supplied report.

Evidence SHA-256:
- V7.0.0 source ZIP: `07c75aff1d13e563a403682c250ddda144ef53bf0e902c056031412950a0e924`
- supplied aggregate TXT: `cb4cd7e3a227ed45b403d90f046dfab0e584604c4a7b872efa215f180ccf7c97`
- supplied logs ZIP: `41be1e97b281a81abf761da8d15fdf330c98ae78735f0b198da6e337dd0dc88a`
- resolved lock: `43cbb89526d501465fc4a86028575f487d4344bca8016d2a7037f817b4413e2b`

The user's independent review also reports 63/63 host and 291/291 original manifest checks. These were repeated on the available source (see current HOST_TEST_LOG and DELIVERY_REPORT).
