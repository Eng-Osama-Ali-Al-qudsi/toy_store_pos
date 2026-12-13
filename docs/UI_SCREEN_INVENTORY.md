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

New or modified screen functionality in PurchaseDetail/Purchases, RetailProduct, Journal, StoreIdentity/backup; global font/surface themes. Existing screen inventory below is historical; complete visual and functional verification not performed.

---

## Historical baseline — V4 and earlier (not current status)

# حصر الشاشات — V4

هذا الحصر مصدر/مسار؛ لا ادعاء تشغيل الشاشة أو مراجعة كل زر.

| الملف | V4 مقارنة بـ V3 | اختبار UI |
|---|---|---|
| `lib/features/retail/presentation/backup_screen.dart` | معدل | NOT RUN |
| `lib/features/retail/presentation/batch_screen.dart` | جديد | NOT RUN |
| `lib/features/retail/presentation/customer_screen.dart` | موروث | NOT RUN |
| `lib/features/retail/presentation/inventory_count_screen.dart` | موروث | NOT RUN |
| `lib/features/retail/presentation/journal_screen.dart` | جديد | NOT RUN |
| `lib/features/retail/presentation/reconciliation_screen.dart` | موروث | NOT RUN |
| `lib/features/retail/presentation/refund_screen.dart` | موروث | NOT RUN |
| `lib/features/retail/presentation/retail_screens.dart` | معدل | NOT RUN |
| `lib/modules/manager/presentation/screens/attendance_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/cashbox_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/expenses_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/home_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/manager_dashboard_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/more_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/products_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/purchase_detail_screen.dart` | معدل | NOT RUN |
| `lib/modules/manager/presentation/screens/purchase_form_screen.dart` | معدل | NOT RUN |
| `lib/modules/manager/presentation/screens/purchases_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/reports_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/sales_screen.dart` | معدل | NOT RUN |
| `lib/modules/manager/presentation/screens/settings_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/store_identity_screen.dart` | معدل | NOT RUN |
| `lib/modules/manager/presentation/screens/supplier_detail_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/supplier_form_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/supplier_payment_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/suppliers_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/users_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/wallet_detail_screen.dart` | موروث | NOT RUN |
| `lib/modules/manager/presentation/screens/wallets_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_attendance_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_change_password_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_dashboard_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_expenses_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_more_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_my_sales_screen.dart` | معدل | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_pos_screen.dart` | معدل | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_profile_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_settings_screen.dart` | موروث | NOT RUN |
| `lib/modules/worker/presentation/screens/worker_sync_screen.dart` | موروث | NOT RUN |
| `lib/shared/screens/change_password_screen.dart` | موروث | NOT RUN |
| `lib/shared/screens/first_run_wizard_screen.dart` | موروث | NOT RUN |
| `lib/shared/screens/manager_login_screen.dart` | موروث | NOT RUN |
| `lib/shared/screens/role_selection_screen.dart` | معدل | NOT RUN |
| `lib/shared/screens/splash_screen.dart` | موروث | NOT RUN |
| `lib/shared/screens/worker_login_screen.dart` | موروث | NOT RUN |
