# V7 additions
See ACCOUNTING_ACCEPTANCE_TESTS.md and CUSTOMER_CREDIT_TESTS.md. Exact fixture balance and grouped reports pass SQL host checks. Actual checkout/collection/return services tests written and unrun. No full trial balance, opening or FX test.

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

# V5.0.0 — validation result

- Host Python 3.13.5 / SQLite 3.46.1: `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tools -p 'verify_*.py' -v` → 55/55 PASS, including all 52 inherited host checks; see `HOST_TEST_LOG.txt`. Inherited tests emit ResourceWarning for unclosed synthetic DB handles; no failures. 3 new tests run SQL literally extracted from actual Dart repositories against synthetic rows: sales totals and profit excluding refunded tax, two-tender listing without duplication, prospective journal period tax and stock adjustment. These tests do not execute Dart transaction code.
- All seven inherited Dart test files (25 test cases) byte-identical to V4.1.1. Six new tests in `test/v5_checkout_integration_test.dart` execute domain rules, production `SaleRepository.postSale` and `RefundRepository.postRefund` in FFI transactions, refund rollback, authorization/oversell rollback, production inventory count posting, and stored menu order. 31 total cases expected; none run for V5 in this environment. Do not equate code-written with passed.
- Flutter/Dart/Android SDK/PowerShell unavailable here. V5 analyze, format, test, APK, integration on actual Android, UI acceptance, performance and signing not run. Run `VERIFY_AND_BUILD.ps1` locally. Previous V4.1.1 success is operator evidence only.
- No existing file removed; inherited schema and migration files, DB helper, all prior tests, analyzer config, Android/iOS files byte-identical. No new schema/table or conversion. Version 5.0.0+8, DB 9, 55 tables, application ID and DB name unchanged.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

Credit return must be posted V8+ received credit purchase, exact original journal cost/currency, returned quantity <= original remainder and in-stock original lot, amount <= unpaid supplier debt; journal payable debit/inventory credit. SQL constraints and report checks host pass; service FFI tests not run. Cash returns, mixed payments, sales tax/discount, FX and opening migration remain unaccepted.

---

## Historical baseline — V4 and earlier (not current status)

# اختبارات القبول المالي V4

المصدر الفعلي للترحيل: JournalRepository.post(Transaction)، داخل معاملة SaleRepository/PurchaseRepository/RefundRepository/ExpenseRepository/SupplierPaymentRepository/CashboxRepository/WalletRepository. `JournalPair` يمثل الطرفين بمبلغ صحيح واحد، والقيد الفريد (source_type, source_id) يمنع ترحيل نفس المصدر مرتين. هذا لا يعني منع إنشاء مصدر جديد مكرر في كل شاشة.

| السيناريو الاصطناعي | المتوقع | نوع ونتيجة الاختبار |
|---|---|---|
| بيع 100.00 وتكلفة 50.00 | مدين خزنة 10000 ودائن مبيعات 10000؛ مدين تكلفة 5000 ودائن مخزون 5000؛ إجمالي الطرفين 15000 | actual SQL `test_actual_journal_report_balanced` PASS |
| تكرار قيد بيع 1 بعد تغيير الكمية | فشل UNIQUE واسترجاع الكمية إلى 8 | SQLite `test_journal_reject_duplicate_rolls_back` PASS |
| مبلغ صفر/كسري أو حسابان متساويان أو FK خاطئ | رفض القيد | actual DDL PASS |
| دفعة 5 × 2.00 ودفعة 8 × 3.00، بيع 6 × 5.00 | FEFO تكلفة 13.00، ربح 17.00، مخزون 7؛ إرجاع 2 من الأولى تكلفة 4.00 ومخزون 9 | اختبار Dart `v8_integration_test.dart` يستدعي خدمات التطبيق؛ NOT RUN |
| فاتورة قديمة ربح 50.00 | التقرير يبقي 50.00 | actual profit SQL PASS |
| بيع بدفعات ربح 40.00، مرتجع 50.00 وتكلفة أصلية 25.00 | صافي ربح 15.00 | actual SQL PASS |
| دفعة آجل للمورد | Debit inventory / Credit supplier؛ عند السداد عكس الذمة إلى حساب الدفع | wiring only؛ اختبار دورة Dart مطلوب |
| مدفوعات مختلطة وجزئية وذمة عميل وضرائب وFX | مقارنات رقمية وتوازن ومطابقة كاملة | NOT_IMPLEMENTED |

لا تعتمد دفتر الحركات كميزان مراجعة أو قائمة دخل؛ لا أرصدة افتتاحية ولا تحويل REAL ولا كل القيود. حركة يدوية غير معروفة التصنيف تستخدم 2990:UNCLASSIFIED، ومرتجع فاتورة سابقة غير مرحلة يعكس التدفق المالي إلى الحساب المعلق دون افتراض COGS تاريخي. الأرقام في هذه الوثيقة أمثلة اختبار فقط وليست بيانات إنتاج.
