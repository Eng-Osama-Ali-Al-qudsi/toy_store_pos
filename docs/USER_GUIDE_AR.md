# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 — دليل البيع الآجل
من حساب المدير: المزيد > العملاء > إضافة عميل > افتح حسابه واضبط الحد الائتماني. من المبيعات اضغط أيقونة نقطة البيع، أضف المنتجات، اختر المحفظة عند الحاجة، ثم في التأكيد فعّل البيع الآجل وحدد العميل والدفعة النقدية/المحفظة والاستحقاق. لا تسجل دفعة وهمية؛ المتبقي يسجل ديناً. للتحصيل: حساب العميل > قبض > المبلغ والوسيلة. للمرتجع: افتح الفاتورة واختر الكمية، يُخفض الدين أولاً ثم يُرد المقبوض الفعلي في حدود الرصيد. التقارير تعرض الدين الجديد الحالي والمتأخر وسندات قبض الفترة قبل المرتجعات. من هوية المتجر اضبط رسالة الفاتورة ومعاينتها؛ من تخصيص العرض أظهر مؤشر المديونيات. بيانات المتجر القديم لا تتغير عند الترقية. اختبر على متجر مستقل قبل العمل الفعلي. لا تدعم النسخة حالياً العملات المتعددة أو الأرقام التسلسلية أو XLSX أو مصمم الفاتورة الكامل.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# دليل V5

في نقطة البيع: اختر المحفظة ثم تأكيد البيع لتفعيل الدفع المختلط، وأدخل المبلغ النقدي؛ الباقي من المحفظة المختارة. بإذن الخصم والضريبة يمكن إدخال مبلغ ثابت أو نسبة مئوية، وتظهر المعاينة النهائية. المرتجع من الفاتورة الأصلية يخصم من حسابَي الدفع الفعليين وفق التوزيع التراكمي، ويُرفض عند عدم كفاية الرصيد. لوحة المدير تعرض فترات زمنية ومقارنة، وقائمة الهوية تسمح بترتيب قائمة المزيد ثم حفظ الترتيب. شاشة القيود تعرض نتائج الحركات المرحلة فقط ولا تمثل حسابات تاريخية كاملة. لا تستخدم البيع الآجل أو تعدد العملات باعتبارهما منجزين.

# V5 — actual UI changes and limitations

Worker POS (also used for manager sales) confirmation has fixed/percent discount, exclusive tax, actual cash+selected wallet tender, live totals, invalid-input feedback. Manager or explicit apply_discount permission required in service. Sales and worker invoice lists/reprints display mixed tender and money adjustments. Refund screen explains net/tax basis. Manager dashboard has day/7/30/365-day filters, equal previous-period comparison, latest 14 active sales dates with actual values and scope label, stale async request guard. Current stock/cash/wallet figures remain current. Journal screen supports date range on activity results. Setup now has language/theme, Cairo/system font, three backgrounds and three brand colors; locale/theme preferences apply immediately, profile/first manager use existing atomic write, no forced onboarding for old stores. Store identity adds reorderable More menu via up/down controls, persisted under `manager_menu_order` in existing settings. Invalid/duplicate keys discarded, missing sections appended; no section hidden or disabled. Live preview remains existing profile preview and draft order. No complete redesign of every screen, full translation, tablet/accessibility verification, invoice layout designer, dashboard widget reorder/disable or per-product feature flags in V5. No claimed UI screenshot or device result.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

من تفاصيل مشتريات آجلة مستلمة ومرحلة محاسبيًا يمكن إنشاء إشعار دائن للكمية المتاحة وفي حدود الدين غير المسدد. ليس ردًا نقديًا. من المتغيرات يمكن تعديل سعر البيع وحد إعادة الطلب جماعيًا وتوليد باركود داخلي للرموز الفارغة. من القيود يمكن عرض حركة الحساب حسب العملة؛ ليست قائمة دخل كاملة. من الهوية يمكن اختيار Cairo أو خط النظام والخلفية ومعاينتها. لا تستخدم بيانات حقيقية قبل التحقق المحلي.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: الإعدادات ← مركز المحركات التجارية ← دفتر الحركات المحاسبية أو تنبيهات الصلاحية. المنتجات ← تفاصيل الخصائص ← توليد التركيبات (مثال المقاس=40,41;اللون=أسود,أبيض) أو الدفعات (تفعيل للمنتج الجديد بمخزون صفر). شراء: أدخل رقم الدفعة والصلاحية والإنتاج اختياريًا؛ بيع: FEFO تلقائي. إتلاف: من شاشة الدفعة. الهوية: وصف وزوايا بطاقات وأزرار. لا تعدل كمية منتج متتبع من البطاقة؛ استخدم الشراء أو المرتجع أو الإتلاف. لا تعتمد على دفتر الحركات كرصيد محاسبي كامل.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7 من إعدادات المدير → مركز المحركات: الجرد، المطابقة/التدقيق، سجل الحقول وصلاحيات العمليات الأربع. في المنتجات: حفظ البطاقة ثم تعبئة الحقول المطلوبة؛ المتغير يرث الحقول من الأصل. في POS: تعليق السلة ثم استعادة السلة من أعلى الشاشة، المخزون لا يحجز ويعاد فحصه؛ الدفع يُختار من جديد. النسخ: كلمة مرور قوية واحفظها منفصلة؛ لا يمكن استرجاعها. إعادة الدخول بعد 24 ساعة. اختبر كل ذلك على بيانات اصطناعية أولًا.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# دليل الاستخدام V2.0.0

1. افتح الإعدادات ← هوية المتجر لاختيار الاسم والشعار والألوان والقالب الموروث. مركز المحركات التجارية يتيح إضافة نشاط بأي اسم وتفعيله. التغيير لا يمس المنتجات أو الفواتير القديمة.
2. من مركز المحركات، عرّف حقولًا حسب النشاط والتصنيف، وحدد النوع والخيارات والترتيب والإلزام والتفعيل. لإخفاء الحقل ألغِ تفعيله؛ البيانات تبقى. لا تغيّر معنى حقل مستخدم؛ أنشئ تعريفًا جديدًا.
3. من بطاقة المنتج افتح الخيارات ← الخصائص والمتغيرات والوحدات والمخزون. أدخل القيم، أضف متغيرًا مستقلًا، أو اختر أصغر وحدة مخزون. مثال: قطعة أساس، كرتون بمعامل 24/1. أو جرام أساس وكيلو 1000/1. لا تسجل كمية كيلو مباشرة في حقل الجرام. السعر لكل وحدة مخزون أساسية. استخدم تسوية برصيد فعلي وسبب، أو أمر شراء لاستلام المخزون.
4. العامل يستخدم POS كالمعتاد. المنتج الذي له وحدات يعرض نافذة كمية ووحدة؛ الكمية في السلة تمثل أصغر وحدة مخزون. ابحث بالاسم/SKU/الباركود/قيم الحقول. الدفع المتاح نقد أو محفظة. لا بيع فوق المخزون.
5. المدير: المشتريات، اختر المنتجات والمتغيرات والوحدة، السعر الأساسي، المورد ونوع الدفع. عند الاستلام، الطلبات الجديدة النقدية تقيد من الخزنة؛ الآجلة تُنشئ دين المورد. يمكن تسجيل سداد المورد من قسمه، ويخصص النظام المبلغ للديون الجديدة بالأقدم أولًا.
6. المدير: المبيعات ← تفاصيل فاتورة ← مرتجع كلي/جزئي. أدخل الكميات والسبب، وتأكد أن الخزنة/المحفظة تستطيع تغطية المبلغ. راجع سجل المرتجعات من المركز. الفاتورة الأصلية تبقى.
7. المزيد ← العملاء: إضافة، تعديل، بحث، وعرض الدين المسجل. لا تسجل بيعًا آجلًا اعتمادًا على هذا القسم؛ لم يُفعّل مسار إنشاء دين العميل.
8. مركز المحركات ← صلاحيات البيع: أوقف/فعّل بيع العامل. التحقق يتم في معاملة البيع، وليس إخفاء زر فقط.
9. النسخ الاحتياطي والاستعادة: احفظ نسخة في مكان آمن، افحص نسخة V6 قبل الاستعادة، اكتب استعادة للتأكيد، ثم سجل الدخول بحساب المدير الموجود فيها. لا ترسل الملف لغير المخولين؛ غير مشفر.
10. اختبر على نسخة اصطناعية أولًا. لا تثبّت فوق التطبيق الحقيقي إلا بعد التحقق من البناء والتوقيع وسلامة الترحيل.
