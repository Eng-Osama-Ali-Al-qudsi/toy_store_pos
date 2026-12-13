# V7.0.1 verification scope
No change to the V10 schema, repository code, or financial/inventory/backup test sources. V7.0.0 operator suite had 43 passes and a sole receipt-widget failure, including successful V10 backup test. V7.0.1 host checks passed; Flutter rerun, Android migration and device restoration remain pending. See VERIFIED_V700_BASELINE.md.

---

## Historical record — superseded where applicable

# Accounting acceptance — V7
| Source transaction | Debit | Credit | Status |
|---|---|---|---|
| sale paid portion | 1000:CASH / 1010:WALLET:id | 4000:SALES / 2100:SALES_TAX | IMPLEMENTED_UNVERIFIED |
| unpaid portion | 1100:CUSTOMER:id | 4000:SALES / 2100:SALES_TAX | IMPLEMENTED_UNVERIFIED |
| cost of sale | 5000:COGS | 1200:INVENTORY | IMPLEMENTED_UNVERIFIED |
| subsequent collection | tender | customer receivable | IMPLEMENTED_UNVERIFIED |
| credit return | sales returns / tax payable | customer receivable then paid tender | IMPLEMENTED_UNVERIFIED |
| return cost | inventory | COGS | IMPLEMENTED_UNVERIFIED |
| balance / overdue SQL fixture | exact integer balance and grouped currency | source journal checked in fixture | TESTED_PASS |
| migration V9->V10 | all original rows unchanged | four additive tables | TESTED_PASS |
Each pair balances in integer minor units. `JournalRepository.post` retains source uniqueness. V7 does not post opening balances, historical reconstruction, period closing, full balance sheet or cash purchase refunds. Existing V6 movement trial report remains a movement trial report, not full trial balance. `CreditRepository.verifyBalances` reconciles current terms to debt projection, gross tender sum, refund allocation total and customer journal net. It does not certify all historical cashbox or wallet movements. See `CUSTOMER_CREDIT_TESTS.md`; actual Dart acceptance unrun. No forced REAL migration.
