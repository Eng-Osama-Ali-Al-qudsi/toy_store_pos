# V9.1.0 — اللغات

New controls in picker, selected attendance/navigation and financial UI use Arabic/English labels where implemented; numerous existing labels remain Arabic-only (e.g. account and journal details). RTL/LTR retained. Full locale and runtime verification pending.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
Existing Arabic/English app locale and direction retained. `RetailLabel` and `RetailDesign.tr` localize selected new status, action, backup, journal, inventory, permission and receipt preview text; user-entered names remain literal. Full English strings, errors, forms, invoice content, package dialogs, number formatting and all RTL/LTR layouts remain incomplete. Per-file direct edits are recorded in COMPLETE_SCREEN_INVENTORY.md; no false percentage of translation coverage. Test RTL bounded form and English status in v9_presentation_test.dart written, not run. Existing language support tests retained.
