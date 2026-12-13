# V9.1.0 — تطوير الواجهات

50 inherited presentation files enumerated; 20 directly modified. Source-level inventory only, not a runtime or visual audit of every control. Every file shares the existing theme where inherited; light/dark/color/font, RTL/LTR, all dimensions and nested dialogs/buttons remain unverified on device. Permission references in source are not a guarantee of comprehensive RBAC. Unchanged is not classified as redesign. New AppearancePicker in core/theme is a real dialog; RetailMetricBanner/Trend are real widgets.

See SCREEN_BY_SCREEN_REDESIGN_REPORT.md for exact file changes and omissions. No visual proof of every screen.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
43/50 inherited UI files directly edited, one new receipt preview, 7 unchanged. Scope varies from status/label improvements to responsive forms and receipt flows; no claim of full redesign. See SCREEN_BY_SCREEN_REDESIGN_REPORT.md, ACCESSIBILITY_REPORT.md and LOCALIZATION_COVERAGE.md. No device render tests run.

---
## Historical record (superseded where applicable)

# V8 targeted UI redesign, not full closure
See COMPLETE_SCREEN_INVENTORY.md for per-file source comparison. Modified manager/worker dashboard navigation to use a shared responsive shell (phone bottom navigation, tablet rail at width >=800 and height >=480). Same callbacks and IndexedStack, same roles/routes. Role selection scrolls on small screens; login forms constrained to 480 logical pixels and use selected brand color. First-run wizard reorganized into six stages with checkpoint/resume, initial operations and confirmation. Identity editor groups fields, constrains workspace width, adds 85–120% font control and preview/reset. POS share action now sends PDF bytes via Printing.sharePdf, not a duplicate print dialog. Theme text families and size factor apply centrally; existing explicit fixed font sizes and certain layout overrides remain.

No rendered APK or physical device screenshot exists from this host. Actual all-screen redesign, complete translations, forms and dialogs accessibility, performance, charting and all-screen RTL/LTR/dark/light validation are incomplete. `test/v8_experience_test.dart` includes responsive navigation and wizard resume widget checks, not executed here. No visual mockup is evidence of implementation.

---
## Historical record (superseded where applicable)

# V7.0.1 targeted UI testability
Stable widget keys only on the existing StoreIdentityScreen; preview/reset/cancel/save behavior unchanged. The strengthened existing test is not yet executed. No broad redesign, no Android visual proof. Independent review: 39/50 UI files unchanged versus V6.

---

## Historical record — superseded where applicable

# V7 UI/UX scope
New account detail, credit checkout controls, sales filter/credit details, debt metric, report cards, editable receipt footer and reset with preview; actual source modifications. No exhaustive redesign, no emulator screenshots. All other sections retain V6 behavior. See current inventory. NOT production validated.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 — actual UI changes and limitations

Worker POS (also used for manager sales) confirmation has fixed/percent discount, exclusive tax, actual cash+selected wallet tender, live totals, invalid-input feedback. Manager or explicit apply_discount permission required in service. Sales and worker invoice lists/reprints display mixed tender and money adjustments. Refund screen explains net/tax basis. Manager dashboard has day/7/30/365-day filters, equal previous-period comparison, latest 14 active sales dates with actual values and scope label, stale async request guard. Current stock/cash/wallet figures remain current. Journal screen supports date range on activity results. Setup now has language/theme, Cairo/system font, three backgrounds and three brand colors; locale/theme preferences apply immediately, profile/first manager use existing atomic write, no forced onboarding for old stores. Store identity adds reorderable More menu via up/down controls, persisted under `manager_menu_order` in existing settings. Invalid/duplicate keys discarded, missing sections appended; no section hidden or disabled. Live preview remains existing profile preview and draft order. No complete redesign of every screen, full translation, tablet/accessibility verification, invoice layout designer, dashboard widget reorder/disable or per-product feature flags in V5. No claimed UI screenshot or device result.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.1 — UI stabilization only

No redesign or new UI functionality. Fixed reported asynchronous context lifetimes, actual dialog closure guards, radio group APIs, const constructors and PDF table helper. Preserved appearance settings and layout, added worker RadioGroup regression test (unexecuted). Existing wider design limitations remain unchanged.

---

## Historical V4.1.0 record — superseded where applicable

# UI/UX V4.1 — partial, unverified

Shared StoreProfile now persists `brand_font` (Cairo or system) and `brand_surface` (default/soft/plain) using existing settings. MaterialApp uses these in both themes, and centralized data table and navigation bar styles. Existing defaults maintained; store identity page offers options, preview and reset without deleting business data. Source-level only: explicit style in older screens may override theme; no screenshot or device validation.

Purchase detail: original total and outstanding amount, credit-note entry per eligible item, prior credit notes, load/error/retry, mounted checks. Purchases summary shows gross all-status order total separately from posted notes per currency, and reloads on return from detail. Product details show variant stock/price/barcode and bulk controls. Journal offers accounts, entries, classified result and paged account detail, with explicit warning about incomplete opening balances and historical coverage. No full visual redesign of all 30 sections; no complete bilingual translation, onboarding or dashboard/section-order customization, no all-screen overflow or accessibility test. All new UIs must be checked with Flutter and Android, including large fonts and Arabic/English.
