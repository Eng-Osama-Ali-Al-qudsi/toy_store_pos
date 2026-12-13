# V9 current status — source release candidate; NOT production approved
Financial logic remains inherited. Sale insertion adds only presentation metadata; no new accounting closure. Opening balances/full statements/FX/cash purchase returns remain open.

---
## Historical record (superseded where applicable)

# V8 finance scope
All V7 sale/credit/collection/refund/journal/purchase/count repositories unchanged; no new historical financial migration, FX or statements. Initial optional wallet has zero balance and no journal movement. Exact legacy data not rewritten. V7.0.1 44-case suite passed on operator device; V8 unverified.

---
## Historical record (superseded where applicable)

# V7 closure update
Credit/deposit, collection, due/limit, debt-first return, customer receivable and grouped debt/overdue report now in source. See FINAL_CLOSURE_MATRIX.md and CUSTOMER_CREDIT_TESTS.md. No full financial statements or opening balances; no FX. Host SQL balance check passes, Dart not run.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# Financial closure — V6
| Requirement | Status / evidence |
|---|---|
| V5 paid split cash+one wallet, invoice discount and exclusive tax, paid sale refunds, count journals | V5 operator suite 31/31 passed; unchanged financial writes in V6; new regression run pending |
| Trial movement report by date and currency | IMPLEMENTED_UNVERIFIED UI; TESTED_PASS exact SQL host, balances both debit/credit and net columns |
| Account movement detail and result | inherited partial prospective journal, not complete general ledger |
| Credit sales, partial receivable payment, customer settlement, paid purchase return | NOT_IMPLEMENTED; avoid using sales/payment flags as workaround |
| Opening balances, REAL migration, complete ledger/trial balance/statutory reports | PARTIALLY_IMPLEMENTED; no forced conversion, no historical reconstruction |
| FX, inclusive tax, per-product discount, shift closing, complete vouchers | NOT_IMPLEMENTED / partial legacy functions |
No financial write logic changed in V6. Report uses retail_journals and retail_journal_pairs, separates currency; absence of an opening balance or postings means it is not a full trial balance or income statement.
