# V9 current status — source release candidate; NOT production approved
No new financial engine. Existing totals and journals unchanged; receipt metadata is not money.

---
## Historical record (superseded where applicable)

# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 credit policy
Same sale/refund/journal engines and original customers/customer_debts/payments. Terms store exact original debt and actual cash/wallet split. New receipt = debit tender / credit customer, never second revenue. Refund cancels outstanding principal first then actual paid tenders; cost/tax reversal uses existing invoice allocation. `payment_method=mixed` is legacy storage compatibility, V10 terms identify credit; `payment_status` pending/partial/paid. Actual payment rows represent only receipts, no fictitious zero payment. Legacy REAL fields remain projections; aggregate mismatches reject credit. Current and overdue reports grouped currency, receipts period gross, invoice-cohort net tender totals labeled separately. Full historic accounting and FX not implemented. See ACCOUNTING_ACCEPTANCE_TESTS.md and CUSTOMER_CREDIT_TESTS.md.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5 — sales, refunds and ledger policy

The existing SaleRepository and RefundRepository own the same SQLite transaction as inventory, lots, audit, cashbox and wallet updates. No parallel stock or financial database. `InvoiceRules` uses integer minor units (2 decimals, BigInt intermediate multiplication) for per-invoice discount and exclusive tax after discount; fixed amounts or percentages to 2 decimal places, 0–100% for rates, round half-up at invoice level. Discount allocated by gross share; tax allocated by net share; final cents allocated cumulatively. Net sales = gross - discount; collected amount = net sales + tax. Tax payable 2100:SALES_TAX is not revenue. Product COGS follows existing purchase snapshot or FEFO lot cost. Original line snapshots are never changed on returns. A refund returns exact cumulative share of each line's net and tax; cumulative payment shares prevent penny drift and exceeding original cash or wallet tender. Refund requires available original tender balances and manager; rejects legacy unjournaled adjusted/mixed invoices, mismatched payments or line values and legacy untracked returns. Only fully paid sales supported, with cash, one wallet or cash plus one wallet. No customer debt, partial payment of an outstanding receivable, multiple wallets, tax inclusive mode, per-item discretionary discounts, rate tables, FX or currency conversion. Current sale discount/tax are whole invoice; no fiscal/legal tax validation.

Journal records both actual tender entries, net revenue, tax payable and once-only COGS, and reversing entries for returns; old unjournaled sales refund via suspense. Inventory count differences at existing product purchase price are posted to stock gain/loss and inventory using the same transaction, tracked lots still guarded. No backfill; prospective journal results for selected dates, classified movements only; not a statutory trial balance or income statement. Legacy REAL compatibility balances remain; no forced rounding or historical conversion. Sales reports use sale cohort (date of original sale) and deduct all related refunds; ledger period uses posting date. Current cash/inventory/wallet balances are not historic period-end balances. Full accounting reconciliation before production remains mandatory.

Example synthetic acceptance: gross 30.00, discount 3.00, tax 2.70, total 29.70; cash 10.00 and wallet 19.70; 3 units at cost 4.00 each. Refund one unit: 9.90 total, cash 3.33 and wallet 6.57; remaining revenue 18.00 excluding tax, tax 1.80, cost 8.00, gross profit 10.00; remaining collected 19.80. Return remaining two units to fully reverse balances and stock. Actual report SQL tested on host; Dart transaction test written, not run.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

V9 supplier credit note uses original purchase cost and preserves original gross invoice; decreases outstanding and debt, records inventory movement and balanced journal in same transaction. Not a refund of paid cash; unsupported when credit insufficient or original non-batch cost differs. Supplier contact edit cannot overwrite financial fields. Account activity and result are prospective movements grouped by currency; REAL legacy values retained, no full accounting closure.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: دفتر حركات لاحقة للترقية مع مبالغ integer، لا ميزان افتتاحي أو تحويل REAL أو ذمم عميل. Batch FEFO cost_total_minor، استرجاع تكلفة الدفعة الأصلية. راجع FINANCIAL_ACCEPTANCE_TESTS.md وACCOUNTING_RECONCILIATION.md.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7 يضيف المطابقة للقراءة فقط، حراسة مالية على المصروفات والخزنة والمحافظ، وجرد ذري للكمية. لا قيد مزدوج أو ترحيل REAL شامل؛ راجع ACCOUNTING_RECONCILIATION.md. وصف V6 أدناه تاريخي.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Financial Engine — policy and limitations

New sales and purchase orders validate nonnegative finite two-decimal amounts and use integer cents (scale 2); checked BigInt multiplication limits a line to 9e12 minor units. New sale price/cost/line total are saved as integer snapshots; new purchase total as integer snapshot. Existing legacy amounts, balances, expense/cashbox/wallet ledgers and reports still use SQLite REAL; compatibility dual write keeps existing screens functional. This is NOT a complete replacement of the accounting representation. No historical rounding is applied, no historical balances re-denominated. Legacy values with more than two nonzero decimal places may be refused by the new flows until explicitly corrected. Currency setting changes rejected by legacy SettingsRepository; no multi-currency conversion.

New paid sales (cash or wallet) atomic: invoice, items, stock, payments, cash/wallet, minor-unit snapshots. Existing invoice unique key rejects duplicate insertion; existing UI processing guard remains. No arbitrary discounts/taxes, credit/mixed/partial customer payments or held-cart persistence added. Price override still follows the existing manager/store policy.

New purchases: create draft/sent/received, receive in transaction with stock, debt/cash posting and posted marker. Cash requires sufficient cashbox funds and records supplier payment. Credit creates supplier_debts and increases supplier balance. New supplier payments require sufficient funds and no overpayment; allocation to V6 purchase debts FIFO (remaining general legacy supplier balance is unallocated). Legacy purchase receipt path is preserved without automatic financial correction because previous posting status is unknown. Current inventory valuation retains old purchase_price approach; receipt does not switch to weighted average.

Refunds: supported paid single-method, zero discount/tax invoices with matching payment and line amounts; partial/full by original sale line, no over-return, cash withdrawal or wallet debit, stock return, audit, request ID unique. Existing unsafe cancelSale path delegates to full remaining refund. Full refunded sale marked returned. Core report repository and sale aggregates reduce partially returned lines; full returned invoices excluded. This is a sale-cohort net view based on original sale date, not accrual accounting by return date. Return history shows actual return date. Not all historical UI totals/reports were changed; reconciliation is required. Old refunds without linked V6 rows are not automatically refunded again. Wallet inactive/insufficient funds blocks refund. No purchase returns, mixed refund allocation, or double-entry general ledger.
