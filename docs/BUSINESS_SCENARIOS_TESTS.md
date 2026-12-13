# V7 update
Use CUSTOMER_CREDIT_TESTS.md on independent test store; include cash/deposit, full credit, multiple subsequent receipts, refunds and overdue. Device scenarios per business remain pending; no production fake records.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 business scenarios — actual versus pending

All business scenarios use existing custom activity, fields, variants, base units and POS; V5 does not add hardcoded commercial categories. Groceries: lot sale/expiry inherited, carton and weights via base unit conversions, test checkout/refund/lot combinations locally. Shoes, clothing, bags: inherited variants, custom attributes, bulk price/barcode; test generator, purchase, discount/tax, mixed tender and refund. Electronics: serial/warranty NOT IMPLEMENTED. Perfume/fabrics/wholesale/retail/custom: use custom activity and units where supported; test quantity conversion, buy/sell/returns, reports. No business E2E executed on device in V5. Synthetic financial checkout FFI tests written, not executed. Legacy toy store migration and retention checked on host with synthetic SQLite records; existing DDL untouched. All prior business acceptance scenarios remain mandatory. Do not use actual merchant data during initial testing.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

New actual-service tests written for credit purchase/lot returns, variant price/barcode operations, backup and supplier contact protection. All Dart scenarios pending execution. No complete end-to-end business scenario accepted.

---

## Historical baseline — V4 and earlier (not current status)

# سيناريوهات الأنشطة — V4

| النشاط | خطوات قبول على التطبيق | الحالة |
|---|---|---|
| بقالة | تفعيل دفعات لمنتج صفر، تعريف قطعة/كرتون 24، استلام كرتون، بيع 3، مرتجع 1؛ FEFO ورفض المنتهي؛ إتلاف دفعة | محرك دفعات مرتبط بالمشتريات/POS/مرتجع؛ actual DDL/filter PASS؛ Dart/Android pending |
| أغذية | دفعتان بتاريخين وتكلفتين مختلفتين، بيع من الأقرب، استرجاع وإتلاف، تنبيه خلال 30 يومًا | Dart FFI scenarios written NOT RUN؛ report SQL PASS |
| أحذية | المقاس=40,41,42,43;اللون=أسود,أبيض,بني → 12 SKU مستقل؛ شراء وبيع أحدها | generator wired؛ Dart test NOT RUN |
| حقائب | نشاط مخصص، خامة/لون/موديل/علامة، خيارات متعددة، تقرير الحقول | V3 سابق + generator؛ لا قبول UI |
| إلكترونيات | تتبع تسلسل وضمان ومرتجع رقم محدد | NOT_IMPLEMENTED |
| ألعاب قديمة | ترقية من V4 عبر V5–V8 دون فقد سجلات مستخدم/فاتورة/مخزون/خزنة | actual migration SQL PASS؛ Android pending |
| ملابس | توليد مقاس/لون وموديل وتعديل أسعار وباركود منفصل | تنفيذ فردي؛ تحرير جماعي غير منفذ |
| متجر مخصص | نشاط وحقول وتصنيف ووحدة، بيع وشراء وتقارير | تكامل جزئي موروث؛ اختبار دورة الجهاز مطلوب |

لا يُصنف أي نشاط على أنه مقبول تجاريًا قبل اختبارات دورته الفعلية على Flutter.
