# V9.1.0 — مصفوفة التخصيص

| Feature | Implementation | Persistence / authorization | Status |
|---|---|---|---|
| HSV/presets | AppearancePicker, StoreIdentityScreen | draft then StoreProvider.save / manager | IMPLEMENTED_UNVERIFIED |
| Text size and contrast | RetailDesign, ToyStoreApp | existing StoreProfile keys | IMPLEMENTED_UNVERIFIED |
| Reset appearance | StoreIdentityScreen | retains logo; explicit save | IMPLEMENTED_UNVERIFIED |
| Layout preview chips | DisplayPreferencesScreen | existing settings | IMPLEMENTED_UNVERIFIED |
| Optional menus | existing profile/display settings | customers and attendance only | PARTIALLY_IMPLEMENTED |
| All report styling/quick links/icons/favorites | existing partial functions | no new parallel store | PARTIALLY_IMPLEMENTED |
| Receipts | V11 historical snapshots retained | existing sale and preview | PARTIALLY_IMPLEMENTED |

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
| Group | Implementation | Persistence | Evidence/status | Open |
|---|---|---|---|---|
| Identity/appearance | StoreIdentityScreen, StoreProfile, app.dart, StoreProvider.save | store_settings; managed logo | IMPLEMENTED_UNVERIFIED | full icon/appearance templates and per-screen parity |
| Adaptive contrast | raw primary plus safe legacy shade; preview; opt-in in wizard | brand_adaptive_contrast | IMPLEMENTED_UNVERIFIED | all custom controls/device contrast |
| Navigation/dashboard | inherited order and safe optional sections, explicit cancel and shortcut preview; reset period key | existing display settings | IMPLEMENTED_UNVERIFIED | broader optional sections, all shortcuts |
| Invoice | editable footer, terms, classic/compact heading, draft PDF | receipt_footer/terms/template and V11 per-sale snapshot | IMPLEMENTED_UNVERIFIED | column editor, more sizes, vouchers |
| Activity/fields/units | inherited retail center | V10 existing tables | PARTIALLY_IMPLEMENTED | onboarding full per-activity config |
| Reboot | existing store settings provider, secure setup checkpoint | SQLite/secure storage | IMPLEMENTED_UNVERIFIED | full device restart tests |

---
## Historical record (superseded where applicable)

# V8 customization
Font size persisted via brand_font_percent; bounded 85–120, preview and safe reset in StoreIdentityScreen. Existing preferences retained (only customers/attendance optional). Setup chooses supported optional sections and stores the same setting; no permission bypass. Full invoice layout, icons and complete section options remain partial. Flutter tests written not run.

---
## Historical record (superseded where applicable)

# V7.0.1 receipt footer
Existing identity screen now has stable test keys. The same widget test verifies edit, keyed preview, reset, scroll back, cancellation and reopening without saving; test remains IMPLEMENTED_UNVERIFIED for this patch. No new customization options or storage changes.

---

## Historical record — superseded where applicable

# V7 customization additions
| Setting | Storage | Consumer | Status |
|---|---|---|---|
| receipt_footer (0–160 chars) | store_settings via StoreProfile, default legacy thanks | identity editor preview/reset, immediate and reprinted receipt PDFs | IMPLEMENTED_UNVERIFIED |
| receivables | existing dashboard_order / dashboard_hidden | display preferences and manager dashboard | IMPLEMENTED_UNVERIFIED |
Financial data cannot be hidden by changing footer; only decorative footer is editable. Current footer is applied to reprints; historical financial snapshots preserved. Existing V6 display preferences remain. Full invoice designer/icon/scale configuration remains incomplete.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# Dynamic customization matrix — V6
| Setting | UI | Persistence / consumer | Status |
|---|---|---|---|
| Name/logo/colors/font/background/card/button | StoreIdentityScreen | StoreProfile/StoreProvider, existing app theme | inherited; prior baseline tested in part |
| Dashboard metrics/order | DisplayPreferencesScreen | dashboard_order/dashboard_hidden; HomeScreen | IMPLEMENTED_UNVERIFIED |
| Quick actions/order/visibility | same | dashboard_shortcuts/dashboard_shortcuts_hidden; HomeScreen | IMPLEMENTED_UNVERIFIED |
| Optional manager menu | same | manager_hidden_menu; MoreScreen & HomeScreen; only customers/attendance can be hidden | IMPLEMENTED_UNVERIFIED |
| Default period/trend | same | dashboard_period/dashboard_trend; HomeScreen | IMPLEMENTED_UNVERIFIED |
| Save without altering identity/business/currency | StoreProvider.writeDisplayPreferences | manager-checked transaction/audit, existing store_settings | Dart integration written; host schema check pass |
| Setup review | FirstRunWizardScreen | same first-manager atomic flow, no production seed | IMPLEMENTED_UNVERIFIED |
| Full font size/icon/printing/receipt/custom widget styles, global translation | existing UI partial | — | PARTIALLY_IMPLEMENTED |
Hidden UI is not RBAC. Essential menu routes remain available. No data deleted. Default settings preserve existing access and add dashboard cards. Period applies on opening a new dashboard instance. Preview shows metric order, not all visual states.
