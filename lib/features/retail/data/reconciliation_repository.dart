import 'credit_repository.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';

/// Diagnostic only: never mutates legacy balances or fabricates historical currency.
class ReconciliationRepository {
  final db=DatabaseHelper.instance;
  Future<List<Map<String,Object?>>> checks() async=>db.transaction((tx)async{
    await StoreProvider.requireManager(tx);
    final queries=<String,String>{
      'فواتير بلا لقطة نقدية دقيقة':'SELECT COUNT(*) AS n FROM sales s LEFT JOIN retail_money_sales m ON m.sale_id=s.id WHERE m.sale_id IS NULL',
      'فواتير تختلف عن اللقطة النقدية':'SELECT COUNT(*) AS n FROM sales s JOIN retail_money_sales m ON m.sale_id=s.id WHERE ABS(s.total_amount*100-m.total_minor)>0.00001',
      'سطور بيع تختلف عن اللقطة النقدية':'SELECT COUNT(*) AS n FROM sale_items s JOIN retail_money_items m ON m.sale_item_id=s.id WHERE ABS(s.total_price*100-m.total_minor)>0.00001 OR ABS(s.unit_price*100-m.price_minor)>0.00001',
      'فواتير مدفوعة دون مطابقة مجموع الدفعات':"SELECT COUNT(*) AS n FROM sales s WHERE s.payment_status='paid' AND s.status='completed' AND NOT EXISTS(SELECT 1 FROM retail_credit_terms t WHERE t.sale_id=s.id) AND ABS(s.total_amount-COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.sale_id=s.id),0))>0.005",
      'مشتريات بلا لقطة نقدية دقيقة':'SELECT COUNT(*) AS n FROM purchases p LEFT JOIN retail_money_purchases m ON m.purchase_id=p.id WHERE m.purchase_id IS NULL',
      'مشتريات تختلف عن اللقطة النقدية':'SELECT COUNT(*) AS n FROM purchases p JOIN retail_money_purchases m ON m.purchase_id=p.id WHERE ABS(p.total_amount*100-m.total_minor)>0.00001',
      'أوامر شراء آجلة لا يطابق المتبقي أصلها بعد الإشعارات الدائنة':"SELECT COUNT(*) AS n FROM purchases p JOIN retail_money_purchases m ON m.purchase_id=p.id WHERE m.posted=1 AND p.payment_type='credit' AND ABS(m.total_minor-(p.paid_amount+p.remaining_amount)*100-COALESCE((SELECT SUM(r.amount_minor) FROM retail_purchase_returns r JOIN purchase_items i ON i.id=r.purchase_item_id WHERE i.purchase_id=p.id),0))>0.00001",
      'إشعارات دائنة بلا قيد مطابق':"SELECT COUNT(*) AS n FROM retail_purchase_returns r WHERE NOT EXISTS(SELECT 1 FROM retail_journals j JOIN retail_journal_pairs p ON p.journal_id=j.id WHERE j.source_type='purchase_return' AND j.source_id=r.id AND j.currency=r.currency AND p.amount_minor=r.amount_minor AND p.credit_account='1200:INVENTORY')",
      'مرتجعات تاريخية بلا سجل دقيق':'SELECT COUNT(*) AS n FROM returns r LEFT JOIN retail_refunds f ON f.return_id=r.id WHERE f.id IS NULL',
      'مرتجعات تختلف عن اللقطة النقدية':'SELECT COUNT(*) AS n FROM returns r JOIN retail_refunds f ON f.return_id=r.id WHERE ABS(r.total_refund*100-f.amount_minor)>0.00001',
      'محافظ لا تطابق الرصيد الافتتاحي والحركات':"SELECT COUNT(*) AS n FROM wallets w WHERE ABS(w.current_balance-w.initial_balance-COALESCE((SELECT SUM(CASE WHEN t.transaction_type='credit' THEN t.amount ELSE -t.amount END) FROM wallet_transactions t WHERE t.wallet_id=w.id),0))>0.005",
      'منتجات بمخزون سالب':'SELECT COUNT(*) AS n FROM products WHERE quantity<0',
      'منتجات منخفضة المخزون':'SELECT COUNT(*) AS n FROM products WHERE is_active=1 AND quantity<=min_quantity_alert',
      'منتجات لم تبع منذ 90 يومًا (مخزون موجب)':"SELECT COUNT(*) AS n FROM products p WHERE p.is_active=1 AND p.quantity>0 AND NOT EXISTS(SELECT 1 FROM sale_items i JOIN sales s ON s.id=i.sale_id WHERE i.product_id=p.id AND s.status IN ('completed','returned') AND date(s.sale_date)>=date('now','-90 days'))",
    };
    final result=<Map<String,Object?>>[];
    for(final e in queries.entries){result.add({'label':e.key,'count':(await tx.rawQuery(e.value)).single['n']});}
    result.add({'label':'منتجات تتبع دفعات غير متطابقة','count':(await tx.rawQuery('SELECT COUNT(*) AS n FROM retail_batch_products t JOIN products p ON p.id=t.product_id WHERE p.quantity<>COALESCE((SELECT SUM(b.remaining_quantity) FROM retail_batches b WHERE b.product_id=p.id),0)')).single['n']});
    var creditMismatch=0;
    try { await CreditRepository.verifyBalances(tx); } catch (_) { creditMismatch=1; }
    result.add({'label':'مطابقة مديونيات V10 (0 سليم / 1 خلل)','count':creditMismatch});
    result.add({'label':'مخالفات العلاقات','count':(await tx.rawQuery('PRAGMA foreign_key_check')).length});
    return result;
  });
  Future<List<Map<String,Object?>>> audit()async{
    final d=await db.database;await StoreProvider.requireManager(d);
    return d.rawQuery('SELECT a.id,a.action,a.entity_type,a.entity_id,a.created_at,u.full_name FROM audit_logs a LEFT JOIN users u ON u.id=a.user_id ORDER BY a.id DESC LIMIT 200');
  }
}
