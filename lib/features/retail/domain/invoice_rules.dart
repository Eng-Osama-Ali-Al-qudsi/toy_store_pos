import 'retail_rules.dart';

/// All allocations are in integer minor units. Tax is exclusive of the price.
/// Cumulative allocation makes partial returns sum exactly to the original.
class InvoiceRules {
  static int share(int amount, int part, int whole) {
    if (amount < 0 || part < 0 || whole <= 0 || part > whole) {
      throw ArgumentError('نسبة توزيع غير صالحة');
    }
    return (BigInt.from(amount) * BigInt.from(part) ~/ BigInt.from(whole)).toInt();
  }

  static int portion(int amount, int before, int quantity, int original) {
    if (quantity <= 0 || before < 0 || before + quantity > original) {
      throw ArgumentError('كمية مرتجع غير صالحة');
    }
    return share(amount, before + quantity, original) - share(amount, before, original);
  }

  /// Percent with two decimals (basis points), rounded half-up.
  static int percentage(int base, String percent) {
    final rate = RetailRules.scaled(percent, 2);
    if (base < 0 || rate > 10000) throw ArgumentError('النسبة بين صفر ومئة');
    return ((BigInt.from(base) * BigInt.from(rate) + BigInt.from(5000)) ~/ BigInt.from(10000)).toInt();
  }

  static List<InvoiceLine> allocate(List<int> gross, int discount, int tax) {
    final exactSubtotal = gross.fold<BigInt>(BigInt.zero, (sum, value) => sum + BigInt.from(value));
    if (exactSubtotal > BigInt.from(9000000000000)) throw ArgumentError('إجمالي الفاتورة كبير جدًا');
    final subtotal = exactSubtotal.toInt();
    if (gross.isEmpty || gross.any((v) => v < 0) || subtotal > 9000000000000 ||
        discount < 0 || discount > subtotal || tax < 0 ||
        (subtotal == discount && tax > 0) || subtotal - discount + tax > 9000000000000) {
      throw ArgumentError('مبالغ الفاتورة غير صالحة');
    }
    var before = 0;
    var netBefore = 0;
    final net = subtotal - discount;
    return [for (final value in gross) (() {
      final d = subtotal == 0 ? 0 : share(discount, before + value, subtotal) - share(discount, before, subtotal);
      before += value;
      final revenue = value - d;
      final t = net == 0 ? 0 : share(tax, netBefore + revenue, net) - share(tax, netBefore, net);
      netBefore += revenue;
      return InvoiceLine(value, d, t);
    })()];
  }
}

class InvoiceLine {
  final int gross, discount, tax;
  const InvoiceLine(this.gross, this.discount, this.tax);
  int get revenue => gross - discount;
  int get total => revenue + tax;
}
