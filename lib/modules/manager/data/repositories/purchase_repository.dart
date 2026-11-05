import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';

class PurchaseRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  PurchaseRepository(this._dbHelper);

  String _getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<int> createPurchase({
    required Map<String, dynamic> purchase,
    required List<Map<String, dynamic>> purchaseItems,
  }) async {
    return await _dbHelper.transaction((txn) async {
      final purchaseWithUuid = {
        ...purchase,
        'uuid': purchase['uuid'] == null || (purchase['uuid'] as String).isEmpty
            ? _uuid.v4()
            : purchase['uuid'],
        'business_date': _getTodayDateString(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'pending',
      };

      final purchaseId = await txn.insert(
        DatabaseConstants.tablePurchases,
        purchaseWithUuid,
      );

      for (var item in purchaseItems) {
        final itemWithUuid = {
          ...item,
          'uuid': _uuid.v4(),
          'purchase_id': purchaseId,
        };

        await txn.insert(
          DatabaseConstants.tablePurchaseItems,
          itemWithUuid,
        );
      }

      return purchaseId;
    });
  }

  Future<Map<String, dynamic>?> getPurchaseById(int id) async {
    final result = await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<List<Map<String, dynamic>>> getPurchaseItems(int purchaseId) async {
    return await _dbHelper.query(
      DatabaseConstants.tablePurchaseItems,
      where: 'purchase_id = ?',
      whereArgs: [purchaseId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllPurchases() async {
    return await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      orderBy: 'purchase_date DESC',
    );
  }

  Future<int> updatePurchaseStatus(int purchaseId, String status) async {
    final Map<String, dynamic> updateData = {
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
      'sync_status': 'updated',
    };

    if (status == 'sent') {
      updateData['sent_at'] = DateTime.now().toIso8601String();
    } else if (status == 'received') {
      updateData['received_at'] = DateTime.now().toIso8601String();
    } else if (status == 'canceled') {
      updateData['canceled_at'] = DateTime.now().toIso8601String();
    }

    return await _dbHelper.update(
      DatabaseConstants.tablePurchases,
      updateData,
      where: 'id = ?',
      whereArgs: [purchaseId],
    );
  }

  Future<int> receivePurchase({
    required int purchaseId,
    required int createdBy,
  }) async {
    return await _dbHelper.transaction((txn) async {
      final purchaseResult = await txn.query(
        DatabaseConstants.tablePurchases,
        where: 'id = ?',
        whereArgs: [purchaseId],
      );

      if (purchaseResult.isEmpty) {
        throw Exception('أمر الشراء غير موجود');
      }

      final purchase = purchaseResult.first;
      final status = purchase['status'] as String? ?? 'draft';

      if (status == 'received') {
        throw Exception('تم استلام هذا الأمر مسبقاً');
      }

      if (status == 'canceled') {
        throw Exception('لا يمكن استلام أمر ملغى');
      }

      final itemsResult = await txn.query(
        DatabaseConstants.tablePurchaseItems,
        where: 'purchase_id = ?',
        whereArgs: [purchaseId],
      );

      for (var item in itemsResult) {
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

          await txn.insert(
            DatabaseConstants.tableInventoryMovements,
            {
              'uuid': _uuid.v4(),
              'product_id': productId,
              'movement_type': 'PURCHASE',
              'quantity': quantity,
              'quantity_before': currentQty,
              'quantity_after': newQty,
              'reference_type': 'purchase',
              'reference_id': purchaseId,
              'reason': 'استلام أمر شراء',
              'created_by': createdBy,
              'created_at': DateTime.now().toIso8601String(),
              'sync_status': 'pending',
            },
          );
        }
      }

      await txn.update(
        DatabaseConstants.tablePurchases,
        {
          'status': 'received',
          'received_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
          'sync_status': 'updated',
        },
        where: 'id = ?',
        whereArgs: [purchaseId],
      );

      return purchaseId;
    });
  }

  Future<List<Map<String, dynamic>>> getPurchasesByStatus(String status) async {
    return await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'purchase_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getPurchasesBySupplier(int supplierId) async {
    return await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
      orderBy: 'purchase_date DESC',
    );
  }

  Future<Map<String, dynamic>> getPurchasesStats() async {
    final totalResult = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count, COALESCE(SUM(total_amount), 0) as total FROM ${DatabaseConstants.tablePurchases}',
    );
    final draftResult = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tablePurchases} WHERE status = "draft"',
    );
    final sentResult = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tablePurchases} WHERE status = "sent"',
    );
    final receivedResult = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tablePurchases} WHERE status = "received"',
    );
    final canceledResult = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tablePurchases} WHERE status = "canceled"',
    );

    return {
      'total_count': totalResult.first['count'] as int? ?? 0,
      'total_amount': (totalResult.first['total'] as num?)?.toDouble() ?? 0,
      'draft_count': draftResult.first['count'] as int? ?? 0,
      'sent_count': sentResult.first['count'] as int? ?? 0,
      'received_count': receivedResult.first['count'] as int? ?? 0,
      'canceled_count': canceledResult.first['count'] as int? ?? 0,
    };
  }

  Future<int> cancelPurchase(int purchaseId, String reason) async {
    return await _dbHelper.update(
      DatabaseConstants.tablePurchases,
      {
        'status': 'canceled',
        'canceled_at': DateTime.now().toIso8601String(),
        'cancel_reason': reason,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [purchaseId],
    );
  }
}