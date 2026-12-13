# V9.1.0 — Design system integration

See FUTURE_2040_DESIGN_SYSTEM.md and per-screen inventory. Shared semantic color helpers, safe scale, state-specific chips, adaptive navigation, banner and real-data trend are implemented in actual widgets. A complete component-by-component audit including every nested dialog is still pending.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
`RetailDesign` provides spacing, contrast ratio, readable foreground, semantic colors, localization helper, bounded form/list/workspace and `RetailStatus` loading/empty/error panels. Applied directly to existing features and manager/worker screens. Status live-region and selectable detail, safe scroll constraints, app-wide button touch targets and focus outlines; existing RetailShell mobile/rail preserved. StoreProfile adaptive mode is opt-in: raw fill and automatically selected contrasting ink for upgraded surfaces, safe darkened primary for legacy white-ink widgets. Theme text styles use saved 85–120% factor without replacing Android system TextScaler. Legacy fixed sizes, hardcoded colors and custom layouts remain. No claim of universal contrast or redesign.

---
## Historical record (superseded where applicable)

# V8 design system additions
RetailShell responsive 800px/480px rail breakpoint; RetailWorkspace constraints; theme fontPercent 85–120 default 100; existing color/spacing/radius/Cairo preserved. Grouped identity and six-step setup. Explicit fixed sizes in legacy screens remain. See screen report; no full redesign.

---
## Historical record (superseded where applicable)

# V7 visual changes and boundaries
CustomerCreditScreen uses RetailWorkspace width constraint, card account summary, list of invoice due dates and ledger, loading/error/empty states, actions via existing retailForm. POS adds credit/deposit confirmation and actual due/debt calculation; invoice credit filter and report cards; StoreIdentityScreen adds footer field, preview and safe reset. Existing V6 design tokens/theme remain, no claims that all other screens are redesigned. See COMPLETE_SCREEN_INVENTORY.md. Widget test of receipt preview/reset written, not run. Arabic-first new account screen; full bilingual accessibility and physical screen rendering unverified.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6 design system — implementation and boundaries
- Existing Material 3 themes in app.dart, StoreProfile color/font/card/button tokens, Cairo offline assets, light/dark preserved.
- `lib/core/theme/retail_design.dart`: shared page width 1100 logical pixels, spacing 12, responsive columns with minimum 160 and max four; used in manager home and More workspace. Touch target token defined; not applied globally.
- Home: responsive cards, metric order, visibility, shortcut ordering, narrower layout, configurable trend and period, improved wrapping. More: centralized color for icons and responsive content width, stored order. Settings: separate editable display configuration with preview chips, cancel/back and reset. Wizard: validated page progression, review before commit. New CSV and movement screens use Material cards, loading/empty/error states and existing theme.
- No claim of complete screen-by-screen redesign. POS, legacy forms, employee views, and many other screens retain previous structure. Full icon, motion, type size, invoice designer, tablet/accessibility and full LTR translations remain outstanding. UI has not been rendered or exercised on Android here.
