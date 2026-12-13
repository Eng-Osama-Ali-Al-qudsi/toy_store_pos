# V7 checks
CreditRepository.verifyBalances reconciles new receivable projection, original debt and paid amounts, gross payments, refund allocations, customer journal net and legacy aggregate consistency. Reconciliation excludes new credit invoices from legacy fully-paid comparison and exposes credit check. Backup restore runs it before commit. No opening journal synthesis, currency conversion or silent historical correction.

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

Two purchase-credit checks added: quantity/amount consistency and matching journal. New account activity and classified movement result grouped by currency are prospective only; not a reconciled general ledger, trial balance or full income statement.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: journal pair واحد يحفظ مدين/دائن متساويين بمبلغ صحيح؛ مصدر فريد. JournalScreen يعرض حركة الحسابات لا أرصدتها. الحساب 2990 معلق للحركة اليدوية ومرتجع تاريخي. لا فتح أرصدة أو اعتماد قوائم مالية؛ مطابقة الدفعات أضيفت.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# Accounting reconciliation — V3.0.0

- المصدر الفعلي الحالي: `sales`, `sale_items`, `payments`, `returns`, `cashbox_transactions`, `wallet_transactions`, `wallets`, `purchases`, `suppliers`, `expenses`. لقطات V6 الصحيحة: `retail_money_sales`, `retail_money_items`, `retail_money_purchases`, `retail_refunds`.
- V7 لا يغير الحقول REAL أو القيم التاريخية أو يضيف أرصدة افتتاحية وهمية. الفواتير التي لا تحمل لقطة تُعد على حدة ولا تُنسب إلى عملة تاريخية مفترضة. فحص الفرق يستخدم حاصل ضرب القيمة المخزنة في 100 مقارنة باللقطة؛ لا يُعد تحويلًا أو تسوية. فحص المدفوعات والمحافظ بهامش 0.005 من العملة القديمة، وليس معيارًا نهائيًا متعدد العملات. قد تكون فروق المحافظ من قيود تاريخية غير مكتملة أو تعديل رصيد، وتحتاج مراجعة.
- `ReconciliationRepository.checks()` يستعمل معاملة قراءة واحدة ويعرض 12 عدادًا من استعلامات فعلية بالإضافة إلى foreign_key_check؛ الوصول مدير فقط. شاشة `ReconciliationScreen` في مركز المحركات. اختبار المضيف ينفذ SQL المستخرج من المستودع ويختبر فرق لقطة اصطناعية. ليس دفتر أستاذ ولا ميزان مراجعة.
- المصروفات الجديدة تتطلب مبلغًا موجبًا بمنزلتين، مستخدمًا مصرحًا، حساب دفع نشطًا ورصيدًا كافيًا، وتكتب تاريخ العملية وحركة الحساب داخل المعاملة. الخزنة والمحافظ تتحقق من المبلغ والصلاحية وهوية المنفذ. لا يزال تمثيل الرصيد REAL؛ لا تغيير للعملات دون مسار ترحيل منفصل.
- الجرد يعدل الكمية وحركتها في معاملة واحدة، ولا يسجل قيد خسارة/ربح مخزون؛ تكلفة الجرد المحاسبية غير مكتملة.
- **قبل اعتماد أي ترحيل مالي شامل:** تصدير قاعدة اختبار اصطناعية، تحديد عملة ودقة كل رصيد تاريخي، مقارنة المجاميع قبل وبعد، تسجيل فروق التقريب لكل سجل، اعتماد سياسة التكلفة والأرصدة الافتتاحية، التحقق من توازن كل قيد وإعادة اختبار البيع/الشراء/المرتجع/الدين والتقارير. لا يوجد دليل على اجتياز هذه الخطوات على بيانات فعلية.
