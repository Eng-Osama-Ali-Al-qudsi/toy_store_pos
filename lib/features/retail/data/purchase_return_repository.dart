import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import '../domain/journal_rules.dart';
import '../domain/retail_rules.dart';
import 'batch_repository.dart';
import 'journal_repository.dart';
import 'retail_repository.dart';

/// Credit note against a posted credit purchase. No cash refund or supplier
/// advance is inferred. Original purchase quantity and total stay immutable.
class PurchaseReturnRepository {
  final DatabaseHelper db;
  PurchaseReturnRepository([DatabaseHelper? helper])
      : db = helper ?? DatabaseHelper.instance;

  Future<List<Map<String, Object?>>> history(int purchaseId) async {
    final d = await db.database;
    await StoreProvider.requireManager(d);
    return d.rawQuery('''SELECT r.*, p.name AS product_name
FROM retail_purchase_returns r JOIN purchase_items i ON i.id=r.purchase_item_id
JOIN products p ON p.id=i.product_id WHERE i.purchase_id=? ORDER BY r.id DESC''', [purchaseId]);
  }

  Future<void> creditNote({required int purchaseId, required int itemId,
      required int quantity, required String reason, required String requestId}) =>
    db.transaction((tx) => post(tx, purchaseId: purchaseId, itemId: itemId,
      quantity: quantity, reason: reason, requestId: requestId));

  /// Also used by FFI tests; authorization is checked here, not just in UI.
  static Future<void> post(Transaction tx, {required int purchaseId,
      required int itemId, required int quantity, required String reason,
      required String requestId}) async {
    final actor = await StoreProvider.requireManager(tx);
    final note = reason.trim();
    if (quantity <= 0 || quantity > 2147483647 || note.isEmpty ||
        note.length > 500 || requestId.isEmpty || requestId.length > 100) {
      throw ArgumentError('كمية أو سبب أو مرجع المرتجع غير صالح');
    }
    final repeated = await tx.query('retail_purchase_returns', where: 'request_id=?', whereArgs: [requestId]);
    if (repeated.isNotEmpty) {
      final r = repeated.single;
      if (r['purchase_item_id'] != itemId || r['quantity'] != quantity || r['reason'] != note || r['actor_id'] != actor) {
        throw StateError('مرجع مستخدم لعملية أخرى');
      }
      final items = await tx.query('purchase_items', where: 'id=? AND purchase_id=?', whereArgs: [itemId,purchaseId]);
      if (items.isEmpty) throw StateError('مرجع أمر شراء غير مطابق');
      return;
    }
    final purchase = (await tx.query('purchases', where: 'id=?', whereArgs: [purchaseId])).single;
    if (purchase['status'] != 'received' || purchase['payment_type'] != 'credit') {
      throw StateError('هذا المسار للأوامر الآجلة المستلمة فقط');
    }
    final currency = await JournalRepository.currency(tx);
    final journal = await tx.query('retail_journals', where: "source_type='purchase' AND source_id=? AND currency=?", whereArgs: [purchaseId,currency]);
    final tracked = await tx.query('retail_money_purchases', where: 'purchase_id=? AND posted=1 AND currency=?', whereArgs: [purchaseId,currency]);
    if (journal.isEmpty || tracked.isEmpty) throw StateError('لا يمكن إرجاع أمر غير مرحل محاسبيًا أو بعملة مختلفة');
    final item = (await tx.query('purchase_items', where: 'id=? AND purchase_id=?', whereArgs: [itemId,purchaseId])).single;
    final returned = (await tx.rawQuery('SELECT COALESCE(SUM(quantity),0) AS n FROM retail_purchase_returns WHERE purchase_item_id=?',[itemId])).single['n'] as int;
    if (quantity > (item['quantity'] as int)-returned) throw StateError('الكمية تتجاوز المتبقي من سطر الشراء');
    final unitCost = RetailRules.minor(item['unit_cost'] as num);
    final amount = RetailRules.lineMinor(unitCost,quantity);
    if (amount <= 0) throw StateError('تكلفة المرتجع غير صالحة');
    final sid = purchase['supplier_id'] as int;
    final debt = (await tx.query('supplier_debts',where:'purchase_id=? AND supplier_id=?',whereArgs:[purchaseId,sid])).single;
    final remaining = RetailRules.minor(debt['remaining_amount'] as num);
    final paid = RetailRules.minor(debt['paid_amount'] as num? ?? 0);
    final original = RetailRules.minor(debt['amount'] as num);
    final prior = (await tx.rawQuery('SELECT COALESCE(SUM(r.amount_minor),0) AS n FROM retail_purchase_returns r JOIN purchase_items i ON i.id=r.purchase_item_id WHERE i.purchase_id=?',[purchaseId])).single['n'] as int;
    final initial = tracked.single['total_minor'] as int;
    final ledger = await tx.query('retail_journal_pairs',where:'journal_id=?',whereArgs:[journal.single['id']]);
    if (ledger.length!=1 || ledger.single['debit_account']!=JournalRules.inventory || ledger.single['credit_account']!=JournalRules.payable(sid) || ledger.single['amount_minor']!=initial || original+prior!=initial || RetailRules.minor(purchase['total_amount'] as num)!=initial) {
      throw StateError('القيد الأصلي أو الإشعارات الدائنة غير مطابقة');
    }
    if (remaining != RetailRules.minor(purchase['remaining_amount'] as num) || paid != RetailRules.minor(purchase['paid_amount'] as num? ?? 0) || remaining+paid != original || amount > remaining) {
      throw StateError('رصيد الدين غير مطابق أو المرتجع يتجاوز الدين المتبقي');
    }
    final supplier = (await tx.query('suppliers',where:'id=?',whereArgs:[sid])).single;
    final balance = RetailRules.minor(supplier['balance'] as num);
    final debtTotal = RetailRules.minor(supplier['total_debt'] as num);
    if (amount > balance || amount > debtTotal) throw StateError('رصيد المورد غير كافٍ لتسوية المرتجع');
    final pid = item['product_id'] as int;
    final product = (await tx.query('products',where:'id=?',whereArgs:[pid])).single;
    final before = product['quantity'] as int;
    if (before < quantity) throw StateError('المخزون غير كافٍ');
    if (await BatchRepository.tracked(tx,pid)) {
      await BatchRepository.verifyQuantity(tx,pid,before);
      final lot = (await tx.query('retail_batches',where:'purchase_item_id=? AND product_id=?',whereArgs:[itemId,pid])).single;
      final left = lot['remaining_quantity'] as int;
      if (left < quantity || lot['cost_minor'] != unitCost) throw StateError('كمية أو تكلفة الدفعة الأصلية غير مطابقة');
      await tx.update('retail_batches',{'remaining_quantity':left-quantity},where:'id=?',whereArgs:[lot['id']]);
    } else if (RetailRules.minor(product['purchase_price'] as num) != unitCost) {
      // No reliable FIFO/average-cost history for legacy non-batch products.
      throw StateError('تكلفة المنتج الحالية تختلف عن تكلفة أمر الشراء؛ يلزم تسوية محاسبية');
    }
    final now = DateTime.now().toIso8601String();
    final id = await tx.insert('retail_purchase_returns',{'request_id':requestId,'purchase_item_id':itemId,'quantity':quantity,'amount_minor':amount,'currency':currency,'actor_id':actor,'reason':note,'created_at':now});
    await tx.update('products',{'quantity':before-quantity,'updated_at':now,'sync_status':'updated'},where:'id=?',whereArgs:[pid]);
    final newRemaining = remaining-amount;
    final status = newRemaining == 0 ? 'paid' : paid > 0 ? 'partial' : 'pending';
    await tx.update('supplier_debts',{'amount':(original-amount)/100,'remaining_amount':newRemaining/100,'status':status,'updated_at':now,'sync_status':'updated'},where:'id=?',whereArgs:[debt['id']]);
    await tx.update('purchases',{'remaining_amount':newRemaining/100,'payment_status':status,'updated_at':now,'sync_status':'updated'},where:'id=?',whereArgs:[purchaseId]);
    await tx.update('suppliers',{'balance':(balance-amount)/100,'total_debt':(debtTotal-amount)/100,'updated_at':now,'sync_status':'updated'},where:'id=?',whereArgs:[sid]);
    await tx.insert('inventory_movements',{'uuid':const Uuid().v4(),'product_id':pid,'movement_type':'MANUAL_REMOVE','quantity':-quantity,'quantity_before':before,'quantity_after':before-quantity,'reference_type':'purchase_return','reference_id':id,'reason':note,'created_by':actor});
    await JournalRepository.post(tx,source:'purchase_return',sourceId:id,actor:actor,date:now.substring(0,10),currency:currency,pairs:[JournalPair(JournalRules.payable(sid),JournalRules.inventory,amount)]);
    await RetailRepository().audit(tx,actor,'retail_purchase_returns',id,'credit_note',note);
  }
}
