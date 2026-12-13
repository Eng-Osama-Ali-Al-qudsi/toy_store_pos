# V5 — actual UI changes and limitations

Worker POS (also used for manager sales) confirmation has fixed/percent discount, exclusive tax, actual cash+selected wallet tender, live totals, invalid-input feedback. Manager or explicit apply_discount permission required in service. Sales and worker invoice lists/reprints display mixed tender and money adjustments. Refund screen explains net/tax basis. Manager dashboard has day/7/30/365-day filters, equal previous-period comparison, latest 14 active sales dates with actual values and scope label, stale async request guard. Current stock/cash/wallet figures remain current. Journal screen supports date range on activity results. Setup now has language/theme, Cairo/system font, three backgrounds and three brand colors; locale/theme preferences apply immediately, profile/first manager use existing atomic write, no forced onboarding for old stores. Store identity adds reorderable More menu via up/down controls, persisted under `manager_menu_order` in existing settings. Invalid/duplicate keys discarded, missing sections appended; no section hidden or disabled. Live preview remains existing profile preview and draft order. No complete redesign of every screen, full translation, tablet/accessibility verification, invoice layout designer, dashboard widget reorder/disable or per-product feature flags in V5. No claimed UI screenshot or device result.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

Variant bulk update of sale price and optional minimum stock; active variants only. Internal INT-UUID barcodes allocated for missing values, not replacing old values. Duplicate input rejected except unchanged historic duplicate. No bulk stock or cost editing, no full import/export.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: VariantMatrix.generate حتى 100 تركيبة؛ SKU مستقل، مخزون صفر، وراثة الوحدات والحقول وتطبيق المحاور المطابقة. Barcode وتكلفة وسعر كل سجل تعدل في بطاقة المنتج. لا تحرير جماعي أو serial.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7: حفظ تعريف/قيمة الحقل مع سجل قبل/بعد ومستخدم، إلزام عند إنشاء/تعديل المنتج، وراثة القيم عند إنشاء متغير، FilterChip للقيم المتعددة. سجل الأنشطة والوحدات كما في V6. توليد التركيبات وإعدادات النشاط الشاملة غير مكتملة.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Dynamic Engine

Activity registry: create arbitrary unique activity labels from settings; choose one to persist `retail_business_id` and align identity. Existing preset choices remain. Custom field definitions can be global or scoped to one activity and/or category. Definitions can change display name/order/required/active/regex; changing type/options/scope after values exist is rejected rather than reinterpreting history. Types: text, integer, decimal, date YYYY-MM-DD, time HH:mm, choice, multi (comma-separated), boolean, HEX color, size, image (managed picker PNG), barcode, unit. Last three textual descriptors except image; no specialized size/unit catalog picker for custom fields. Required is enforced when saving the dynamic field panel, not when saving the original basic product form. Disabling a field does not erase values. Field values participate in manager and POS search, and a manager report lists first 500 values including hidden definitions. No historical field revision log or grouped financial aggregation by fields.

Variants: create from parent product; independent SKU, barcode, prices, reorder minimum, initial quantity zero. Use standard purchase/stock adjustment to populate stock. Child rows appear in the same legacy product list, sale and purchase screens. No combinatorial attribute editor, stock migration or inherited field values. Parent remains sellable if it has its own stock. Child attributes are currently a single descriptive string, not dimension/value join tables.

Units: choose smallest stock unit once, then define same-dimension rational conversion per product. 1 carton = 24 pieces; 0.25 kg = 250 grams if gram is base and factor 1000. Quantities with up to 6 decimal places must convert to an exact positive integer base quantity; no rounding stock. Price is per base unit, not per chosen package. The legacy invoice records normalized base quantities; selected unit display and conversion snapshots are not yet separately stored. Base units for legacy products label existing integers, do not convert. Never change the meaning of an existing balance silently.

Stock: adjustment with reason and actor, movement list (last 100); existing product edits that change quantity also create movements. No lot/expiry/serial enforcement or formal count session in V2.
