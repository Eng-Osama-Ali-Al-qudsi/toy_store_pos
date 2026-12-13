import 'invoice_rules.dart';

/// An entry pair has one debit and one credit of the same integer amount.
/// Accounts are stable codes; wallet/supplier subaccounts use their source IDs.
class JournalPair {
  final String debit;
  final String credit;
  final int amount;
  const JournalPair(this.debit, this.credit, this.amount);
  void validate() {
    if (debit.isEmpty || credit.isEmpty || debit == credit ||
        amount <= 0 || amount > 9000000000000) {
      throw ArgumentError('قيد محاسبي غير صالح');
    }
  }
}

class JournalRules {
  static String paymentAccount(String method, int? walletId) {
    if (method == 'cash' && walletId == null) return '1000:CASH';
    if (method == 'wallet' && walletId != null && walletId > 0) {
      return '1010:WALLET:$walletId';
    }
    throw ArgumentError('حساب دفع غير صالح');
  }
  static String receivable(int customerId) => '1100:CUSTOMER:$customerId';
  static String payable(int supplierId) => '2000:SUPPLIER:$supplierId';
  static const inventory = '1200:INVENTORY';
  static const revenue = '4000:SALES';
  static const returns = '4100:SALES_RETURNS';
  static const taxPayable = '2100:SALES_TAX';
  static const stockGain = '4200:STOCK_GAIN';
  static const stockLoss = '5100:STOCK_LOSS';
  static const cogs = '5000:COGS';
  static const expenses = '6000:EXPENSE';
  // Manual movements have no reliable counterparty in the legacy form.
  static const clearing = '2990:UNCLASSIFIED';

  /// Allocate collected tax across actual payment accounts without rounding drift.
  static List<JournalPair> settlement(Map<String,int> accounts, int tax, int cost, {bool refund = false}) {
    final total = accounts.values.fold<int>(0, (sum, n) => sum + n);
    if (accounts.values.any((n) => n < 0) || tax < 0 || tax > total || cost < 0) {
      throw ArgumentError('تسوية محاسبية غير صالحة');
    }
    var before = 0;
    final pairs = <JournalPair>[];
    for (final entry in accounts.entries) {
      final amount = entry.value;
      if (amount == 0) continue;
      final t = InvoiceRules.portion(tax, before, amount, total);
      before += amount;
      pairs.addAll(refund ? JournalRules.refund(entry.key, amount, 0, tax:t) : JournalRules.sale(entry.key, amount, 0, tax:t));
    }
    if (cost > 0) pairs.add(refund ? JournalPair(inventory,cogs,cost) : JournalPair(cogs,inventory,cost));
    return pairs;
  }

  static List<JournalPair> sale(String payment, int total, int cost, {int tax = 0}) => [
    if (total - tax > 0) JournalPair(payment, revenue, total - tax),
    if (tax > 0) JournalPair(payment, taxPayable, tax),
    if (cost > 0) JournalPair(cogs, inventory, cost),
  ];
  static List<JournalPair> refund(String payment, int total, int cost, {int tax = 0}) => [
    if (total - tax > 0) JournalPair(returns, payment, total - tax),
    if (tax > 0) JournalPair(taxPayable, payment, tax),
    if (cost > 0) JournalPair(inventory, cogs, cost),
  ];
}
