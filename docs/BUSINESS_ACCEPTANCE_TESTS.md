# V9 current status — source release candidate; NOT production approved
Retain earlier activity acceptance scenarios; no new end-to-end business or Android device execution. For grocery, shoes, bags, clothing, toys, electronics and custom activity run creation/identity change, product fields, purchase, sale, credit/return, count, backup restore, and restart under both languages and themes. Compare all balances before/after theme changes and V11 migration. Serial/warranty acceptance cannot pass until implemented. New receipt integration test is written, not run. Host SQL preservation checks passed.

---
## Historical record (superseded where applicable)

# V8 business acceptance
All previous scenario requirements retained. Additional fresh-store/resume and Android scenarios in ONBOARDING_ACCEPTANCE_TESTS.md and ANDROID_DEVICE_ACCEPTANCE.md. No new end-to-end device tests executed. Serial/FX/XLSX scenarios remain blocked by missing functionality.

---
## Historical record (superseded where applicable)

# V7 new acceptance
New credit acceptance fixture uses actual Dart repositories (unrun) and SQL host queries (pass). Required grocery/shoes/bags/clothing/electronics/toys/perfume/custom end-to-end device workflows are still unexecuted for V7. Electronics serial/warranty requirement NOT_IMPLEMENTED. V6 CSV/variants/units/expiry baseline retained; passing V6 unit tests do not certify all business workflows. See CUSTOMER_CREDIT_TESTS.md and SERIAL_NUMBER_ACCEPTANCE_TESTS.md.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# Business acceptance — current verification
V5 operator tests passed, not evidence of all business UI scenarios. V6 regression tests written: CSV exact price/quoted Arabic, duplicate batch rollback, required fields and worker rejection; display persistence and worker rejection; journal period/balance and responsive grid; display widget draft preview. Run with `flutter test --reporter expanded`.
| Scenario | Next device acceptance |
|---|---|
| Grocery | create carton conversion, purchase lot, sell piece/weight, partial refund and compare balance |
| Shoes | generate color-size variants, CSV independent products, purchase/sell correct variant |
| Bags/custom | new activity + fields, CSV valid and invalid required fields, sales and return |
| Electronics | BLOCKED on serial/warranty integration |
| Existing toys | restore synthetic V5 clone, verify all stock/invoices/users before and after update |
| Customization | reorder/hide dashboard and optional modules, restart, restore, inspect shortcuts and all essential screens |
| Accounting | paid split sale with tax/discount/refund, count, supplier credit note, reconcile period movements; full credit/FX/openings remain blocked |
All V6 Flutter/Android scenarios remain unexecuted. No synthetic production seed.
