import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/sale_model.dart';
import '../models/sale_item_model.dart';

class SaleRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  SaleRepository(this._dbHelper);

  String _getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  // ===== توليد رقم فاتورة =====
  Future<String> generateInvoiceNumber() async {
    final today = DateTime.now();
    final dateStr = '${today.year}${today.month.toString().padLeft(2, '0')}${today.day.toString().padLeft(2, '0')}';

    final result = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSales} WHERE invoice_number LIKE ?',
      ['INV-$dateStr-%'],
    );

    final count = result.first['count'] as int? ?? 0;
    return 'INV-$dateStr-${(count + 1).toString().padLeft(4, '0')}';
  }

  // ===== إنشاء بيع مع عناصره (Atomic Transaction) =====
  Future<int> createSale({
    required SaleModel sale,
    required List<SaleItemModel> saleItems,
    int? walletId,
  }) async {
    return await _dbHelper.transaction((txn) async {
      final saleWithUuid = sale.copyWith(
        uuid: sale.uuid.isEmpty ? _uuid.v4() : sale.uuid,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // ✅ 1. إدراج البيع
      final saleId = await txn.insert(
        DatabaseConstants.tableSales,
        {
          ...saleWithUuid.toDatabaseMap(),
          'business_date': _getTodayDateString(),
        },
      );

      // ✅ 2. إضافة عناصر البيع + تحديث المخزون
      for (var item in saleItems) {
        final itemWithSaleId = item.copyWith(
          uuid: _uuid.v4(),
          saleId: saleId,
        );
        await txn.insert(
          DatabaseConstants.tableSaleItems,
          itemWithSaleId.toDatabaseMap(),
        );

        // ✅ تحديث المخزون مع فحص الكمية
        final products = await txn.query(
          DatabaseConstants.tableProducts,
          where: 'id = ?',
          whereArgs: [item.productId],
        );

        if (products.isNotEmpty) {
          final currentQuantity = products.first['quantity'] as int? ?? 0;

          // ✅ فحص: منع البيع أكثر من المتوفر
          if (currentQuantity < item.quantity) {
            throw Exception(
              'الكمية غير كافية للمنتج. المتوفر: $currentQuantity، المطلوب: ${item.quantity}',
            );
          }

          final newQuantity = currentQuantity - item.quantity;

          await txn.update(
            DatabaseConstants.tableProducts,
            {
              'quantity': newQuantity,
              'updated_at': DateTime.now().toIso8601String(),
              'sync_status': 'updated',
            },
            where: 'id = ?',
            whereArgs: [item.productId],
          );

          // تسجيل حركة المخزون
          await txn.insert(
            DatabaseConstants.tableInventoryMovements,
            {
              'uuid': _uuid.v4(),
              'product_id': item.productId,
              'movement_type': 'SALE',
              'quantity': -item.quantity,
              'quantity_before': currentQuantity,
              'quantity_after': newQuantity,
              'reference_type': 'sale',
              'reference_id': saleId,
              'reason': 'بيع - فاتورة ${sale.invoiceNumber}',
              'created_by': sale.soldBy,
              'created_at': DateTime.now().toIso8601String(),
              'sync_status': 'pending',
            },
          );
        }
      }

      // ✅ 3. تسجيل الدفع (payments)
      await txn.insert(
        DatabaseConstants.tablePayments,
        {
          'uuid': _uuid.v4(),
          'sale_id': saleId,
          'payment_method': sale.paymentMethod == 'wallet' ? 'wallet' : 'cash',
          'wallet_id': walletId,
          'amount': sale.totalAmount,
          'created_at': DateTime.now().toIso8601String(),
          'sync_status': 'pending',
        },
      );

      // ✅ 4. معالجة الدفع حسب الطريقة
      if (sale.paymentMethod == 'cash') {
        // ✅ 4.a نقداً → إيداع في الخزنة
        final balanceResult = await txn.rawQuery(
          'SELECT COALESCE(SUM(CASE WHEN transaction_type IN ("SALE", "DEPOSIT", "RETURN") THEN amount ELSE -amount END), 0) as balance FROM ${DatabaseConstants.tableCashboxTransactions}',
        );
        final currentBalance = (balanceResult.first['balance'] as num?)?.toDouble() ?? 0;

        await txn.insert(
          DatabaseConstants.tableCashboxTransactions,
          {
            'uuid': _uuid.v4(),
            'transaction_type': 'SALE',
            'amount': sale.totalAmount,
            'balance_before': currentBalance,
            'balance_after': currentBalance + sale.totalAmount,
            'reason': 'بيع - فاتورة ${sale.invoiceNumber}',
            'reference_type': 'sale',
            'reference_id': saleId,
            'business_date': _getTodayDateString(),
            'created_by': sale.soldBy,
            'created_at': DateTime.now().toIso8601String(),
            'sync_status': 'pending',
          },
        );
      } else if (sale.paymentMethod == 'wallet' && walletId != null) {
        // ✅ 4.b محفظة → زيادة رصيد المحفظة
        final walletResult = await txn.query(
          DatabaseConstants.tableWallets,
          where: 'id = ?',
          whereArgs: [walletId],
        );

        if (walletResult.isNotEmpty) {
          final currentWalletBalance = (walletResult.first['current_balance'] as num?)?.toDouble() ?? 0;
          final newWalletBalance = currentWalletBalance + sale.totalAmount;

          // تحديث رصيد المحفظة
          await txn.update(
            DatabaseConstants.tableWallets,
            {
              'current_balance': newWalletBalance,
              'updated_at': DateTime.now().toIso8601String(),
              'sync_status': 'updated',
            },
            where: 'id = ?',
            whereArgs: [walletId],
          );

          // تسجيل حركة المحفظة
          await txn.insert(
            DatabaseConstants.tableWalletTransactions,
            {
              'uuid': _uuid.v4(),
              'wallet_id': walletId,
              'transaction_type': 'credit',
              'amount': sale.totalAmount,
              'balance_before': currentWalletBalance,
              'balance_after': newWalletBalance,
              'reference_type': 'sale',
              'reference_id': saleId,
              'sale_id': saleId,
              'description': 'بيع - فاتورة ${sale.invoiceNumber}',
              'business_date': _getTodayDateString(),
              'created_by': sale.soldBy,
              'created_at': DateTime.now().toIso8601String(),
              'sync_status': 'pending',
            },
          );
        }
      }

      return saleId;
    });
  }

  // ===== جلب المبيعات حسب التاريخ =====
  Future<List<Map<String, dynamic>>> getSalesByDate(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      where: 'sale_date BETWEEN ? AND ? AND status = ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String(), 'completed'],
      orderBy: 'sale_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getSalesByUser(int userId) async {
    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      where: 'sold_by = ? AND status = ?',
      whereArgs: [userId, 'completed'],
      orderBy: 'sale_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllSales() async {
    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      orderBy: 'sale_date DESC',
      limit: 100,
    );
  }

  Future<List<Map<String, dynamic>>> getAllSalesWithDetails() async {
    return await _dbHelper.rawQuery('''
      SELECT 
        s.*,
        u.full_name as worker_name,
        u.username as worker_username,
        w.name as wallet_name,
        w.wallet_number as wallet_number
      FROM ${DatabaseConstants.tableSales} s
      LEFT JOIN ${DatabaseConstants.tableUsers} u ON s.sold_by = u.id
      LEFT JOIN ${DatabaseConstants.tablePayments} p ON p.sale_id = s.id
      LEFT JOIN ${DatabaseConstants.tableWallets} w ON p.wallet_id = w.id
      ORDER BY s.sale_date DESC
      LIMIT 200
    ''');
  }

  Future<List<Map<String, dynamic>>> getSalesByUserWithDetails(int userId) async {
    return await _dbHelper.rawQuery('''
      SELECT 
        s.*,
        u.full_name as worker_name,
        w.name as wallet_name,
        w.wallet_number as wallet_number
      FROM ${DatabaseConstants.tableSales} s
      LEFT JOIN ${DatabaseConstants.tableUsers} u ON s.sold_by = u.id
      LEFT JOIN ${DatabaseConstants.tablePayments} p ON p.sale_id = s.id
      LEFT JOIN ${DatabaseConstants.tableWallets} w ON p.wallet_id = w.id
      WHERE s.sold_by = ?
      ORDER BY s.sale_date DESC
    ''', [userId]);
  }

  Future<Map<String, dynamic>?> getSaleById(int id) async {
    final sales = await _dbHelper.query(
      DatabaseConstants.tableSales,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (sales.isNotEmpty) {
      return sales.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getSaleItems(int saleId) async {
    return await _dbHelper.query(
      DatabaseConstants.tableSaleItems,
      where: 'sale_id = ?',
      whereArgs: [saleId],
    );
  }

  Future<double> getTotalSalesByDate(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final result = await _dbHelper.rawQuery(
      'SELECT COALESCE(SUM(total_amount), 0) as total FROM ${DatabaseConstants.tableSales} WHERE sale_date BETWEEN ? AND ? AND status = ?',
      [startDate.toIso8601String(), endDate.toIso8601String(), 'completed'],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<double> getTotalProfitByDate(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final result = await _dbHelper.rawQuery('''
      SELECT COALESCE(SUM(si.profit_amount), 0) as total_profit
      FROM ${DatabaseConstants.tableSaleItems} si
      INNER JOIN ${DatabaseConstants.tableSales} s ON si.sale_id = s.id
      WHERE s.sale_date BETWEEN ? AND ? AND s.status = 'completed'
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    return (result.first['total_profit'] as num?)?.toDouble() ?? 0;
  }

  Future<int> getSalesCountByDate(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final result = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSales} WHERE sale_date BETWEEN ? AND ? AND status = ?',
      [startDate.toIso8601String(), endDate.toIso8601String(), 'completed'],
    );

    return result.first['count'] as int? ?? 0;
  }

  Future<List<Map<String, dynamic>>> getSalesByDateRange(
      DateTime startDate,
      DateTime endDate,
      ) async {
    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      where: 'sale_date BETWEEN ? AND ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'sale_date DESC',
    );
  }

  Future<int> cancelSale(int saleId, String reason) async {
    return await _dbHelper.transaction((txn) async {
      final saleResult = await txn.query(
        DatabaseConstants.tableSales,
        where: 'id = ?',
        whereArgs: [saleId],
      );

      if (saleResult.isEmpty) return -1;

      final items = await txn.query(
        DatabaseConstants.tableSaleItems,
        where: 'sale_id = ?',
        whereArgs: [saleId],
      );

      for (var item in items) {
        final productId = item['product_id'] as int;
        final quantity = item['quantity'] as int;

        final productResult = await txn.query(
          DatabaseConstants.tableProducts,
          where: 'id = ?',
          whereArgs: [productId],
        );

        if (productResult.isNotEmpty) {
          final currentQty = productResult.first['quantity'] as int? ?? 0;
          final newQty = currentQty + quantity;

          await txn.update(
            DatabaseConstants.tableProducts,
            {
              'quantity': newQty,
              'updated_at': DateTime.now().toIso8601String(),
              'sync_status': 'updated',
            },
            where: 'id = ?',
            whereArgs: [productId],
          );
        }
      }

      return await txn.update(
        DatabaseConstants.tableSales,
        {
          'status': 'cancelled',
          'notes': reason,
          'updated_at': DateTime.now().toIso8601String(),
          'sync_status': 'updated',
        },
        where: 'id = ?',
        whereArgs: [saleId],
      );
    });
  }
}