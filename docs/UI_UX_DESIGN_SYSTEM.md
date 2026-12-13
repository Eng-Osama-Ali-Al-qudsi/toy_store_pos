# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 — actual UI changes and limitations

Worker POS (also used for manager sales) confirmation has fixed/percent discount, exclusive tax, actual cash+selected wallet tender, live totals, invalid-input feedback. Manager or explicit apply_discount permission required in service. Sales and worker invoice lists/reprints display mixed tender and money adjustments. Refund screen explains net/tax basis. Manager dashboard has day/7/30/365-day filters, equal previous-period comparison, latest 14 active sales dates with actual values and scope label, stale async request guard. Current stock/cash/wallet figures remain current. Journal screen supports date range on activity results. Setup now has language/theme, Cairo/system font, three backgrounds and three brand colors; locale/theme preferences apply immediately, profile/first manager use existing atomic write, no forced onboarding for old stores. Store identity adds reorderable More menu via up/down controls, persisted under `manager_menu_order` in existing settings. Invalid/duplicate keys discarded, missing sections appended; no section hidden or disabled. Live preview remains existing profile preview and draft order. No complete redesign of every screen, full translation, tablet/accessibility verification, invoice layout designer, dashboard widget reorder/disable or per-product feature flags in V5. No claimed UI screenshot or device result.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

StoreProfile adds Cairo/system font and default/soft/plain background, shared light/dark theme and navigation/DataTable styling, identity preview. Legacy overrides remain, full RTL/LTR and responsive validation not run.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: StoreProfile radius 0–32 ووصف، ThemeData light/dark، معاينة؛ لا كل Widgets أو لغة/شاشات/إمكانية وصول. راجع UI_UX_COMPLETION_REPORT.md.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# V3 design system — scope and usage

المصدر المركزي الموروث: `lib/app.dart` (Material 3 وThemeData فاتح/داكن)، `core/store/store_profile.dart` (primary/secondary/accent)، `core/theme/theme_provider.dart` و`core/localization/locale_provider.dart`. Cairo محلي، هوية المتجر ديناميكية، اسم الحزمة والمشغل ثابتان حفاظًا على توافق الترقية.

التطوير الجديد: `RetailForm` يحافظ على المدخلات عند فشل الحفظ، ويوفر قائمة اختيار وFilterChip متعدد وصورة مدارة، مع منع تكرار الحفظ. الجرد يستخدم قوائم lazy بناء على بيانات حقيقية، حالات تحميل/فراغ/خطأ، وحوار تأكيد قبل الترحيل أو الإلغاء. المطابقة تعرض العدادات وسجل التدقيق في تبويبين مع تحديث صريح. POS يضيف تعليق/استعادة بأيقونات مع تعطيل الإجراء حسب حالة السلة. حوارات المصروفات تنتظر الحفظ وتعرض الخطأ بدل تكرار العملية. استُخدمت ألوان Material المشتقة من theme دون فرض هوية جديدة.

ليس إعادة تصميم لجميع الشاشات؛ الحقول الجديدة بالعربية في الغالب، لا ضمان LTR كامل، لا تخصيص جديد لأشكال البطاقات والخطوط والأيقونات. تحقق الجهاز المطلوب: 320dp/360dp/tablet، خط 1.0 و1.5 و2.0، RTL/LTR، الوضعان، وصول قارئ الشاشة، لوحة المفاتيح، الدوران، منع Overflow وتوقيت التحميل. لا توجد نتائج تصوير أو قياسات أداء من جهاز فعلي.
