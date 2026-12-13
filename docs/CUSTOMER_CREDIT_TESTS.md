# V7.0.1 verification scope
No change to the V10 schema, repository code, or financial/inventory/backup test sources. V7.0.0 operator suite had 43 passes and a sole receipt-widget failure, including successful V10 backup test. V7.0.1 host checks passed; Flutter rerun, Android migration and device restoration remain pending. See VERIFIED_V700_BASELINE.md.

---

## Historical record — superseded where applicable

# Customer credit — V7 acceptance and operating guide
State: IMPLEMENTED_UNVERIFIED for runtime. Five SQLite host tests (including source linkage) pass; they do not execute Dart. Seven new Flutter tests are written in two test files (six integration/unit and one widget); not run here.

## Procedure
1. Manager: More > Customers > create/select customer > account > credit limit. The initial limit is zero; manager must explicitly set it. The balance of legacy customer debts must match `customers.total_debt`; mismatches are rejected, never auto-corrected.
2. Manager: Sales > POS icon. Add products, select wallet if desired, confirm, select credit/deposit, choose customer, enter cash and optional selected wallet amount, due date YYYY-MM-DD. Preview exact remaining amount, then commit. Original sale, lines, stock, actual payments, existing debt row, V10 terms and journal are written in one transaction. No synthetic cash movement for unpaid balance.
3. Customer account > invoice > receipt. Choose cash or active wallet. The receipt ID and audit record identify the settlement; new receipts are unique by request ID and rejected if re-used for different payloads. Screen shows invoice, remaining amount, due date, later payments, overdue state and posted customer ledger. Receipts are recorded in the actual payments table and cashbox/wallet transaction tables, not another ledger.
4. From Sales > invoice > return, specify quantities. Reduce unpaid principal first; any excess reverses collected cash, then original wallets sorted by account code, limited to unrefunded amounts. If actual tender balance is insufficient, roll back stock, refunds, debt and journal. Original invoice total remains immutable. Full return marks original sale returned. Legacy unmatched debts are not collectible through this screen. Deactivation blocked while unresolved debt exists.
5. Manager reports: current new receivables and overdue by currency, period gross subsequent collections, invoice-cohort net tender receipts. Dashboard metric is configurable. Period collections are not net revenue; current debt does not change with report date filter. Customer ledger is posted movements, not a historical opening balance.

## Required acceptance case (synthetic fixture; amounts in YER)
| Action | Cash cumulative | Remaining debt | Inventory |
|---|---:|---:|---:|
| sell 10 x 10,000; receive 30,000 | 30,000 | 70,000 | 0 |
| collect 20,000 | 50,000 | 50,000 | 0 |
| retry same receipt | 50,000 | 50,000 | 0 |
| attempt overpay 50,000.01 | unchanged | 50,000 | 0 |
| return 2 units | 50,000 | 30,000 | 2 |
| return remaining 8 units | 0 | 0 | 10 |
SQL host test uses fixture and actual balance/report query, not the production sale service. Actual service test: `test/v7_credit_integration_test.dart`, `100000 sale / ...` (unrun). Other service tests: pure credit and wallet receipt/return; credit limit/worker denial; rollback when original cash insufficient; encrypted V10 backup roundtrip; receipt settings unit test. Widget `test/v7_receipt_widget_test.dart` (unrun). Acceptance requires all tests and real device workflow.

## Known limits
Credit creation, collection, limits, account read and return are manager-only. No fine-grained delegation; no legacy debt reconstruction; no foreign exchange; no multi-wallet initial checkout (cash + one wallet + receivable). A receipt is a recorded voucher/ledger reference, not a separate printable voucher PDF. Customer screen Arabic-first; dates local business date. Stable request IDs survive retry within current UI dialog; no cross-crash draft persistence for receipt forms. A retry of an already fully returned sale or past due terms is rejected rather than duplicated. Amount precision two decimals; legacy aggregates remain REAL projections.
