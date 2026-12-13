import '../../../../features/retail/data/journal_repository.dart';
import '../../../../features/retail/domain/journal_rules.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../features/retail/domain/retail_rules.dart';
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
      final actor=await StoreProvider.requireManager(txn);
      if(actor!=payment.createdBy || RetailRules.minor(payment.amount)<=0 || !['cash','wallet'].contains(payment.paymentMethod))throw StateError('دفعة غير صالحة');
      if(payment.paymentMethod=='wallet' && (await txn.query('wallets',where:'id=? AND is_active=1',whereArgs:[payment.walletId])).isEmpty)throw StateError('المحفظة غير متاحة');
      final supplierCheck=await txn.query('suppliers',where:'id=? AND is_active=1',whereArgs:[payment.supplierId]);
      if(supplierCheck.isEmpty)throw StateError('المورد غير متاح');
      if(payment.amount>(supplierCheck.single['balance'] as num? ?? 0)+0.0000001)throw StateError('الدفعة تتجاوز رصيد الدين');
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

        if(cashboxBalance+0.0000001<payment.amount)throw StateError('رصيد الخزنة غير كاف');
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
          if(currentWalletBalance+0.0000001<payment.amount)throw StateError('رصيد المحفظة غير كاف');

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

      // Allocate to V6 purchase debts FIFO; legacy supplier opening debt remains unallocated.
      var left=RetailRules.minor(payment.amount);
      final debts=await txn.rawQuery('SELECT d.* FROM supplier_debts d JOIN retail_money_purchases m ON m.purchase_id=d.purchase_id WHERE d.supplier_id=? AND d.remaining_amount>0 AND m.posted=1 ORDER BY d.id',[payment.supplierId]);
      for(final debt in debts){
        if(left==0)break;
        if(payment.purchaseId!=null && debt['purchase_id']!=payment.purchaseId)continue;
        final remaining=RetailRules.minor(debt['remaining_amount'] as num);
        final take=left<remaining?left:remaining;left-=take;
        final paid=RetailRules.minor(debt['paid_amount'] as num? ?? 0)+take;
        final pid=debt['purchase_id'];
        await txn.update('supplier_debts',{'paid_amount':paid/100,'remaining_amount':(remaining-take)/100,'status':take==remaining?'paid':'partial'},where:'id=?',whereArgs:[debt['id']]);
        await txn.update('purchases',{'paid_amount':paid/100,'remaining_amount':(remaining-take)/100,'payment_status':take==remaining?'paid':'partial'},where:'id=?',whereArgs:[pid]);
      }
      if(payment.purchaseId!=null && left>0)throw StateError('الدفعة لا تطابق دين أمر الشراء');
      await JournalRepository.post(txn,source:'supplier_payment',sourceId:paymentId,actor:actor,date:_getTodayDateString(),currency:await JournalRepository.currency(txn),pairs:[JournalPair(JournalRules.payable(payment.supplierId),JournalRules.paymentAccount(payment.paymentMethod,payment.walletId),RetailRules.minor(payment.amount))]);
      return paymentId;
    });
  }

  Future<List<SupplierPaymentModel>> getPaymentsBySupplier(int supplierId) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final result = await _dbHelper.query(
      DatabaseConstants.tableSupplierPayments,
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
      orderBy: 'created_at DESC',
    );
    return result.map((p) => SupplierPaymentModel.fromMap(p)).toList();
  }

  Future<List<SupplierPaymentModel>> getAllPayments() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final result = await _dbHelper.query(
      DatabaseConstants.tableSupplierPayments,
      orderBy: 'created_at DESC',
    );
    return result.map((p) => SupplierPaymentModel.fromMap(p)).toList();
  }

  Future<double> getTotalPaidToSupplier(int supplierId) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final result = await _dbHelper.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM ${DatabaseConstants.tableSupplierPayments} WHERE supplier_id = ?',
      [supplierId],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }
}