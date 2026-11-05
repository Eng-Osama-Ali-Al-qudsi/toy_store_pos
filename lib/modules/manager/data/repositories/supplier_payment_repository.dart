import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/supplier_payment_model.dart';

class SupplierPaymentRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  SupplierPaymentRepository(this._dbHelper);

  String _getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<int> addPayment(SupplierPaymentModel payment) async {
    return await _dbHelper.transaction((txn) async {
      final paymentWithUuid = SupplierPaymentModel(
        id: payment.id,
        uuid: payment.uuid.isEmpty ? _uuid.v4() : payment.uuid,
        supplierId: payment.supplierId,
        purchaseId: payment.purchaseId,
        amount: payment.amount,
        paymentMethod: payment.paymentMethod,
        walletId: payment.walletId,
        notes: payment.notes,
        businessDate: _getTodayDateString(),
        createdBy: payment.createdBy,
        createdAt: DateTime.now(),
      );

      final paymentId = await txn.insert(
        DatabaseConstants.tableSupplierPayments,
        paymentWithUuid.toDatabaseMap(),
      );

      final supplierResult = await txn.query(
        DatabaseConstants.tableSuppliers,
        where: 'id = ?',
        whereArgs: [payment.supplierId],
      );

      if (supplierResult.isNotEmpty) {
        final currentBalance = (supplierResult.first['balance'] as num?)?.toDouble() ?? 0;
        final currentTotalPaid = (supplierResult.first['total_paid'] as num?)?.toDouble() ?? 0;

        await txn.update(
          DatabaseConstants.tableSuppliers,
          {
            'balance': currentBalance - payment.amount,
            'total_paid': currentTotalPaid + payment.amount,
            'updated_at': DateTime.now().toIso8601String(),
            'sync_status': 'updated',
          },
          where: 'id = ?',
          whereArgs: [payment.supplierId],
        );
      }

      if (payment.paymentMethod == 'cash') {
        final balanceResult = await txn.rawQuery(
          'SELECT COALESCE(SUM(CASE WHEN transaction_type IN ("SALE", "DEPOSIT", "RETURN") THEN amount ELSE -amount END), 0) as balance FROM ${DatabaseConstants.tableCashboxTransactions}',
        );
        final cashboxBalance = (balanceResult.first['balance'] as num?)?.toDouble() ?? 0;

        await txn.insert(
          DatabaseConstants.tableCashboxTransactions,
          {
            'uuid': _uuid.v4(),
            'transaction_type': 'WITHDRAWAL',
            'amount': payment.amount,
            'balance_before': cashboxBalance,
            'balance_after': cashboxBalance - payment.amount,
            'reason': 'سداد للمورد',
            'reference_type': 'supplier_payment',
            'reference_id': paymentId,
            'business_date': _getTodayDateString(),
            'created_by': payment.createdBy,
            'created_at': DateTime.now().toIso8601String(),
            'sync_status': 'pending',
          },
        );
      }

      if (payment.paymentMethod == 'wallet' && payment.walletId != null) {
        final walletResult = await txn.query(
          DatabaseConstants.tableWallets,
          where: 'id = ?',
          whereArgs: [payment.walletId],
        );

        if (walletResult.isNotEmpty) {
          final currentWalletBalance = (walletResult.first['current_balance'] as num?)?.toDouble() ?? 0;

          await txn.update(
            DatabaseConstants.tableWallets,
            {
              'current_balance': currentWalletBalance - payment.amount,
              'updated_at': DateTime.now().toIso8601String(),
              'sync_status': 'updated',
            },
            where: 'id = ?',
            whereArgs: [payment.walletId],
          );

          await txn.insert(
            DatabaseConstants.tableWalletTransactions,
            {
              'uuid': _uuid.v4(),
              'wallet_id': payment.walletId,
              'transaction_type': 'debit',
              'amount': payment.amount,
              'balance_before': currentWalletBalance,
              'balance_after': currentWalletBalance - payment.amount,
              'reference_type': 'supplier_payment',
              'reference_id': paymentId,
              'description': 'سداد للمورد',
              'business_date': _getTodayDateString(),
              'created_by': payment.createdBy,
              'created_at': DateTime.now().toIso8601String(),
              'sync_status': 'pending',
            },
          );
        }
      }

      return paymentId;
    });
  }

  Future<List<SupplierPaymentModel>> getPaymentsBySupplier(int supplierId) async {
    final result = await _dbHelper.query(
      DatabaseConstants.tableSupplierPayments,
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
      orderBy: 'created_at DESC',
    );
    return result.map((p) => SupplierPaymentModel.fromMap(p)).toList();
  }

  Future<List<SupplierPaymentModel>> getAllPayments() async {
    final result = await _dbHelper.query(
      DatabaseConstants.tableSupplierPayments,
      orderBy: 'created_at DESC',
    );
    return result.map((p) => SupplierPaymentModel.fromMap(p)).toList();
  }

  Future<double> getTotalPaidToSupplier(int supplierId) async {
    final result = await _dbHelper.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM ${DatabaseConstants.tableSupplierPayments} WHERE supplier_id = ?',
      [supplierId],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }
}