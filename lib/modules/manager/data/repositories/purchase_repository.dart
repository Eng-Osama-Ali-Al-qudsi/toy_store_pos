import '../../../../features/retail/data/batch_repository.dart';
import '../../../../features/retail/data/journal_repository.dart';
import '../../../../features/retail/domain/journal_rules.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../features/retail/domain/retail_rules.dart';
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
      final actor=await StoreProvider.requireManager(txn);
      if(purchase['created_by']!=actor || purchaseItems.isEmpty || !['draft','sent','received'].contains(purchase['status'])) throw StateError('أمر شراء غير صالح');
      var total=0;
      for(final item in purchaseItems){final q=item['quantity'] as int;final cost=RetailRules.minor(item['unit_cost'] as num);if(q<=0||cost<=0||RetailRules.lineMinor(cost,q)!=RetailRules.minor(item['total_cost'] as num))throw StateError('سطر شراء غير صالح');total+=RetailRules.lineMinor(cost,q);if(total>9000000000000)throw StateError('إجمالي كبير جدًا');}
      if(total!=RetailRules.minor(purchase['total_amount'] as num))throw StateError('إجمالي الشراء غير مطابق');
      final purchaseWithUuid = {
        ...purchase,
        'status':purchase['status']=='received'?'draft':purchase['status'],
        'remaining_amount':total/100,
        'paid_amount':0.0,
        'payment_status':'pending',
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

        itemWithUuid.remove('lot_number');itemWithUuid.remove('produced_on');itemWithUuid.remove('expires_on');
        final lineId=await txn.insert(DatabaseConstants.tablePurchaseItems,itemWithUuid);
        await BatchRepository.savePurchaseInfo(txn,lineId,item['product_id'] as int,item);
      }

      final currency=(await txn.query('store_settings',where:'key=?',whereArgs:['default_currency']));
      await txn.insert('retail_money_purchases',{'purchase_id':purchaseId,'total_minor':total,'currency':currency.isEmpty?'YER':currency.single['value']});
      if(purchase['status']=='received')await _receive(txn,purchaseId,actor);
      return purchaseId;
    });
  }

  Future<Map<String, dynamic>?> getPurchaseById(int id) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final result = await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<List<Map<String, dynamic>>> getPurchaseItems(int purchaseId) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return _dbHelper.rawQuery('SELECT i.*,b.lot_number,b.produced_on,b.expires_on FROM purchase_items i LEFT JOIN retail_purchase_batch_info b ON b.purchase_item_id=i.id WHERE i.purchase_id=? ORDER BY i.id',[purchaseId]);
  }

  Future<List<Map<String, dynamic>>> getAllPurchases() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      orderBy: 'purchase_date DESC',
    );
  }

  Future<int> updatePurchaseStatus(int purchaseId, String status) async {
    return _dbHelper.transaction((txn) async {
      await StoreProvider.requireManager(txn);
      final p=(await txn.query('purchases',where:'id=?',whereArgs:[purchaseId])).single;
      final old=p['status'];
      if(!((old=='draft' && status=='sent') || (['draft','sent'].contains(old) && status=='canceled'))) throw StateError('انتقال غير صالح لحالة الشراء');
      final date=DateTime.now().toIso8601String();
      return txn.update('purchases',{'status':status,'updated_at':date,'sync_status':'updated',if(status=='sent')'sent_at':date,if(status=='canceled')'canceled_at':date},where:'id=?',whereArgs:[purchaseId]);
    });
  }

  Future<int> receivePurchase({
    required int purchaseId,
    required int createdBy,
  }) async {
    return _dbHelper.transaction((txn) async {
      final actor=await StoreProvider.requireManager(txn);
      if(actor!=createdBy)throw StateError('هوية المستلم غير مطابقة');
      return _receive(txn,purchaseId,actor);
    });
  }

  Future<int> _receive(Transaction txn,int purchaseId,int createdBy) async {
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
        if(quantity<=0)throw StateError('كمية شراء غير صالحة');

        final productResult = await txn.query(
          DatabaseConstants.tableProducts,
          where: 'id = ?',
          whereArgs: [productId],
        );

        if (productResult.isEmpty) throw StateError('المنتج غير موجود');
        if (productResult.isNotEmpty) {
          final currentQty = productResult.first['quantity'] as int? ?? 0;
          final newQty = currentQty + quantity;
          await BatchRepository.receive(txn,item,currentQty);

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

      // New V6 orders: post stock and financial obligation/payment atomically.
      // Existing V4/V5 orders retain old behavior; no assumptions about prior payment.
      final tracked=await txn.query('retail_money_purchases',where:'purchase_id=?',whereArgs:[purchaseId]);
      if(tracked.isNotEmpty){
        if(tracked.single['posted']==1)throw StateError('تم قيد أمر الشراء');
        final total=tracked.single['total_minor'] as int;
        final currentCurrency=await txn.query('store_settings',where:'key=?',whereArgs:['default_currency']);
        if((currentCurrency.isEmpty?'YER':currentCurrency.single['value'])!=tracked.single['currency'])throw StateError('عملة الشراء غير متطابقة');
        final sid=purchase['supplier_id'] as int?;
        if(sid==null)throw StateError('المورد مطلوب');
        final supplier=(await txn.query('suppliers',where:'id=? AND is_active=1',whereArgs:[sid])).single;
        final date=DateTime.now().toIso8601String();
        if(purchase['payment_type']=='credit'){
          await txn.update('suppliers',{'balance':(supplier['balance'] as num? ?? 0)+total/100,'total_debt':(supplier['total_debt'] as num? ?? 0)+total/100,'updated_at':date},where:'id=?',whereArgs:[sid]);
          await txn.insert('supplier_debts',{'uuid':_uuid.v4(),'supplier_id':sid,'purchase_id':purchaseId,'amount':total/100,'remaining_amount':total/100});
          await txn.update('purchases',{'paid_amount':0.0,'remaining_amount':total/100,'payment_status':'pending'},where:'id=?',whereArgs:[purchaseId]);
        }else if(purchase['payment_type']=='cash'){
          final balance=(await txn.rawQuery("SELECT COALESCE(SUM(CASE WHEN transaction_type IN ('SALE','DEPOSIT','RETURN') THEN amount ELSE -amount END),0) AS balance FROM cashbox_transactions")).single['balance'] as num;
          if(balance+0.0000001<total/100)throw StateError('رصيد الخزنة غير كاف للشراء');
          final payment=await txn.insert('supplier_payments',{'uuid':_uuid.v4(),'supplier_id':sid,'purchase_id':purchaseId,'amount':total/100,'payment_method':'cash','business_date':_getTodayDateString(),'created_by':createdBy});
          await txn.insert('cashbox_transactions',{'uuid':_uuid.v4(),'transaction_type':'WITHDRAWAL','amount':total/100,'balance_before':balance,'balance_after':balance-total/100,'reference_type':'supplier_payment','reference_id':payment,'reason':'شراء ${purchase['purchase_number']}','business_date':_getTodayDateString(),'created_by':createdBy});
          await txn.update('suppliers',{'total_paid':(supplier['total_paid'] as num? ?? 0)+total/100,'updated_at':date},where:'id=?',whereArgs:[sid]);
          await txn.update('purchases',{'paid_amount':total/100,'remaining_amount':0.0,'payment_status':'paid'},where:'id=?',whereArgs:[purchaseId]);
        }else{throw StateError('نوع الدفع غير صالح');}
        await JournalRepository.post(txn,source:'purchase',sourceId:purchaseId,actor:createdBy,date:_getTodayDateString(),currency:tracked.single['currency'] as String,pairs:[JournalPair(JournalRules.inventory,purchase['payment_type']=='credit'?JournalRules.payable(sid):JournalRules.paymentAccount('cash',null),total)]);
        await txn.update('retail_money_purchases',{'posted':1},where:'purchase_id=?',whereArgs:[purchaseId]);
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
  }

  Future<List<Map<String, dynamic>>> getPurchasesByStatus(String status) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'purchase_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getPurchasesBySupplier(int supplierId) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.query(
      DatabaseConstants.tablePurchases,
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
      orderBy: 'purchase_date DESC',
    );
  }

  Future<Map<String, dynamic>> getPurchasesStats() async {
    await StoreProvider.requireManager(await _dbHelper.database);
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

    final creditNotes=await _dbHelper.rawQuery('SELECT currency,SUM(amount_minor) AS amount_minor FROM retail_purchase_returns GROUP BY currency ORDER BY currency');
    return {
      'credit_notes':creditNotes,
      'total_count': totalResult.first['count'] as int? ?? 0,
      'total_amount': (totalResult.first['total'] as num?)?.toDouble() ?? 0,
      'draft_count': draftResult.first['count'] as int? ?? 0,
      'sent_count': sentResult.first['count'] as int? ?? 0,
      'received_count': receivedResult.first['count'] as int? ?? 0,
      'canceled_count': canceledResult.first['count'] as int? ?? 0,
    };
  }

  Future<int> cancelPurchase(int purchaseId, String reason) async {
    return _dbHelper.transaction((txn) async {
      await StoreProvider.requireManager(txn);
      final p=(await txn.query('purchases',where:'id=?',whereArgs:[purchaseId])).single;
      if(!['draft','sent'].contains(p['status']) || reason.trim().isEmpty)throw StateError('لا يمكن إلغاء أمر مستلم أو ملغى');
      final date=DateTime.now().toIso8601String();
      return txn.update('purchases',{'status':'canceled','canceled_at':date,'cancel_reason':reason,'updated_at':date,'sync_status':'updated'},where:'id=?',whereArgs:[purchaseId]);
    });
  }
}
