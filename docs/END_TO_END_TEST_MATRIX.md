# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 additions
See CUSTOMER_CREDIT_TESTS.md: real service-level integration tests for credit sale, receipt, refund, limit/RBAC, insufficient balance rollback and encrypted restore; no E2E run. User's V6 baseline remains successful. All full device scenarios pending.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 business scenarios — actual versus pending

All business scenarios use existing custom activity, fields, variants, base units and POS; V5 does not add hardcoded commercial categories. Groceries: lot sale/expiry inherited, carton and weights via base unit conversions, test checkout/refund/lot combinations locally. Shoes, clothing, bags: inherited variants, custom attributes, bulk price/barcode; test generator, purchase, discount/tax, mixed tender and refund. Electronics: serial/warranty NOT IMPLEMENTED. Perfume/fabrics/wholesale/retail/custom: use custom activity and units where supported; test quantity conversion, buy/sell/returns, reports. No business E2E executed on device in V5. Synthetic financial checkout FFI tests written, not executed. Legacy toy store migration and retention checked on host with synthetic SQLite records; existing DDL untouched. All prior business acceptance scenarios remain mandatory. Do not use actual merchant data during initial testing.

# V5.0.0 — validation result

- Host Python 3.13.5 / SQLite 3.46.1: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` → 55/55 PASS, including all 52 inherited host checks; see `HOST_TEST_LOG.txt`. Inherited tests emit ResourceWarning for unclosed synthetic DB handles; no failures. 3 new tests run SQL literally extracted from actual Dart repositories against synthetic rows: sales totals and profit excluding refunded tax, two-tender listing without duplication, prospective journal period tax and stock adjustment. These tests do not execute Dart transaction code.
- All seven inherited Dart test files (25 test cases) byte-identical to V4.1.1. Six new tests in `test/v5_checkout_integration_test.dart` execute domain rules, production `SaleRepository.postSale` and `RefundRepository.postRefund` in FFI transactions, refund rollback, authorization/oversell rollback, production inventory count posting, and stored menu order. 31 total cases expected; none run for V5 in this environment. Do not equate code-written with passed.
- Flutter/Dart/Android SDK/PowerShell unavailable here. V5 analyze, format, test, APK, integration on actual Android, UI acceptance, performance and signing not run. Run `VERIFY_AND_BUILD.ps1` locally. Previous V4.1.1 success is operator evidence only.
- No existing file removed; inherited schema and migration files, DB helper, all prior tests, analyzer config, Android/iOS files byte-identical. No new schema/table or conversion. Version 5.0.0+8, DB 9, 55 tables, application ID and DB name unchanged.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

V9 FFI tests written for real purchase return, backup, supplier and variants; not run. Host SQL verification 49/49. No Android end-to-end acceptance. See REGRESSION_TEST_REPORT.md.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: سيناريوهات القبول في BUSINESS_SCENARIOS_TESTS.md وFINANCIAL_ACCEPTANCE_TESTS.md؛ SQL المضيف ناجح في حالات محددة، اختبارات Dart FFI مكتوبة غير منفذة؛ لا قبول end-to-end على جهاز.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# End-to-end acceptance matrix

| السيناريو | خطوات القبول على الجهاز | حالة التنفيذ / الاختبار |
|---|---|---|
| متجر ألعاب قديم | استنساخ قاعدة اصطناعية V4/V5/V6، افتح V7، راجع المستخدمين والرصيد والمنتجات والفواتير والحضور | SQL host pass؛ sqflite والجهاز لم يشغلا |
| بقالة | إعداد نشاط، وحدة كرتون 24 قطعة، شراء 2، بيع 3، تحقق 45، مرتجع 1 ثم تحقق 46، وزن 0.25kg→250g | اختبار تحويل مرجعي V6 ناجح؛ الدورة الفعلية غير مختبرة |
| أحذية | تعريف مقاس/لون، متغيران، مخزون مستقل، بيع أحدهما | SQL V6 ناجح؛ إنشاء وتوليد الشبكة الكاملة غير مكتمل |
| حقائب | حقول خامة/موديل متعددة وقائمة، حفظ وتعديل وتعطيل حقل، البحث والتقرير | تاريخ/SQL V7 مرجعي ناجح؛ واجهة وإلزام Dart غير مشغّل |
| أغذية | استلام دفعة، منع بيع المنتهي وإرجاعها | غير منفذ بالكامل؛ مانع إصدار |
| إلكترونيات | شراء أرقام تسلسلية ثم بيع/مرتجع رقم واحد | غير منفذ؛ مانع إصدار |
| نشاط مخصص | إضافة نشاط، تعريف حقول، تبديل النشاط دون حذف القيم | SQL V6/V7 ناجح؛ UI غير مشغل |
| جرد | كامل/تصنيفي، عد كل عنصر، ترحيل، منع جلسة قديمة عند حدوث حركة (حتى الصافي صفر)، إلغاء | ثلاث محاكاة SQL مرجعية ناجحة؛ المستودع/الشاشة غير مشغلين |
| تعليق | تعليق، إعادة فتح التطبيق، استعادة بنفس المستخدم، تغيير كمية، بيع، إزالة السلة ذريًا، فشل الفاتورة يبقيها | محاكاة SQL ناجحة؛ POS غير مشغل |
| مصروف | نقدي ومحفظة، مبلغ سالب، رصيد غير كاف، عامل مرفوض، ضغط مزدوج | الحراسة في المصدر، تشغيل Dart غير متاح |
| ضريبة/دين/خصم/دفع مختلط | التحقق من القيد والأرصدة والمرتجع | غير مكتمل |
| الأمان | محاولات دخول 5، انتهاء الجلسة، العامل يحاول عملية ممنوعة، سجل تدقيق | مصدر فقط؛ يحتاج اختبار جهاز |
| النسخ | V7 تصدير/تشفير، كلمة مرور خاطئة، ملف تالف، استعادة V6 وV7، مقارنة الصور والسجلات | مرجع Python AES-GCM + محاكاة SQLite؛ Dart/Android غير مشغل |
| الأداء | 10k منتج اصطناعي، بحث، تقارير، جرد، نسخ، ضغط الذاكرة | غير مقاس |
| البناء | pub get، analyze، flutter test، debug APK، توقيع أصلي | غير منفذ بسبب البيئة |
