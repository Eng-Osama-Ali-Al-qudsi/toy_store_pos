import 'credit_repository.dart';
import 'package:sqflite/sqflite.dart';
import '../domain/invoice_rules.dart';
import 'batch_repository.dart';
import 'journal_repository.dart';
import '../domain/journal_rules.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import '../domain/retail_rules.dart';
import 'retail_repository.dart';

/// Refunds for paid and V10 credit invoices; allocated discount and tax are immutable.
class RefundRepository {
  final db = DatabaseHelper.instance;
  static const uuid = Uuid();
  Future<List<Map<String,Object?>>> lines(int saleId) async {
    final d=await db.database; await StoreProvider.requireManager(d);
    return d.rawQuery('SELECT i.*, COALESCE(i.product_name_snapshot,p.name) AS item_name, i.quantity-COALESCE((SELECT SUM(l.quantity) FROM retail_refund_lines l WHERE l.sale_item_id=i.id),0) AS remaining FROM sale_items i JOIN products p ON p.id=i.product_id WHERE i.sale_id=?',[saleId]);
  }
  Future<int> refund({required int saleId,required String requestId,required Map<int,int> quantities,required String reason,bool allRemaining=false}) async => db.transaction((tx) => postRefund(tx,saleId:saleId,requestId:requestId,quantities:quantities,reason:reason,allRemaining:allRemaining));
  static Future<int> postRefund(DatabaseExecutor tx,{required int saleId,required String requestId,required Map<int,int> quantities,required String reason,bool allRemaining=false}) async {
    final actor=await StoreProvider.requireManager(tx);
    if(reason.trim().isEmpty || requestId.isEmpty) throw ArgumentError('سبب المرتجع مطلوب');
    final prior=await tx.rawQuery('SELECT f.return_id,r.sale_id FROM retail_refunds f JOIN returns r ON r.id=f.return_id WHERE f.request_id=?',[requestId]);
    if(prior.isNotEmpty){
      if(prior.single['sale_id']!=saleId)throw StateError('طلب مكرر غير مطابق');
      final id=prior.single['return_id'] as int;
      final previous=(await tx.query('returns',where:'id=?',whereArgs:[id])).single;
      final lines=await tx.query('retail_refund_lines',where:'return_id=?',whereArgs:[id]);
      final requested=Map<int,int>.fromEntries(quantities.entries.where((e)=>e.value!=0));
      if(previous['reason']!=reason.trim()||(!allRemaining&&(requested.length!=lines.length||lines.any((r)=>requested[r['sale_item_id'] as int]!=r['quantity']))))throw StateError('طلب مكرر غير مطابق');
      return id;
    }
    final sale=(await tx.query('sales',where:'id=?',whereArgs:[saleId])).single;
    final credit=await CreditRepository.forSale(tx,saleId);
    if(sale['status']!='completed' || (credit==null && sale['payment_status']!='paid') || !['cash','wallet','mixed'].contains(sale['payment_method']))throw StateError('المرتجع متاح فقط للفاتورة المدفوعة بالكامل');
    final existing=await tx.rawQuery('SELECT r.id FROM returns r LEFT JOIN retail_refunds f ON f.return_id=r.id WHERE r.sale_id=? AND f.id IS NULL',[saleId]);
    if(existing.isNotEmpty)throw StateError('للفاتورة مرتجعات قديمة تحتاج تسوية يدوية');
    final payments=await tx.query('payments',where:'sale_id=?',whereArgs:[saleId]);
    final method=sale['payment_method'] as String;
    final originalTotal=RetailRules.minor(sale['total_amount'] as num);
    final cashRows=payments.where((r)=>r['payment_method']=='cash').toList();
    final walletRows=payments.where((r)=>r['payment_method']=='wallet').toList();
    if(credit==null && (cashRows.length!=(method=='wallet'?0:1)||walletRows.length!=(method=='cash'?0:1)||cashRows.length+walletRows.length!=payments.length||cashRows.any((r)=>r['wallet_id']!=null)||walletRows.any((r)=>r['wallet_id']==null)))throw StateError('الدفع الأصلي غير مطابق');
    final cashPaid=cashRows.fold<int>(0,(n,r)=>n+RetailRules.minor(r['amount'] as num));
    final walletPaid=walletRows.fold<int>(0,(n,r)=>n+RetailRules.minor(r['amount'] as num));
    if(credit==null&&(cashPaid+walletPaid!=originalTotal||(method=='mixed'&&(cashPaid<=0||walletPaid<=0))))throw StateError('مجموع الدفع الأصلي غير مطابق');
    final walletId=credit!=null||walletRows.isEmpty?null:walletRows.single['wallet_id'] as int;
    final rows=await tx.rawQuery('SELECT i.*, i.quantity-COALESCE((SELECT SUM(l.quantity) FROM retail_refund_lines l WHERE l.sale_item_id=i.id),0) AS remaining FROM sale_items i WHERE i.sale_id=?',[saleId]);
    final journaled=(await tx.query('retail_journals',where:'source_type=? AND source_id=?',whereArgs:['sale',saleId])).isNotEmpty;
    final adjusted=RetailRules.minor(sale['discount'] as num? ?? 0)>0||RetailRules.minor(sale['tax_amount'] as num? ?? 0)>0;
    if((adjusted||method=='mixed'||credit!=null)&&!journaled)throw StateError('فاتورة قديمة معدلة تحتاج تسوية محاسبية');
    final chosen=<Map<String,Object?>>[];
    var total=0;
    var taxTotal=0;
    var full=true;
    var invoiceTotal=0, invoiceDiscount=0, invoiceTax=0;
    for(final row in rows){
      final id=row['id'] as int;
      final original=row['quantity'] as int;
      final remaining=row['remaining'] as int;
      final q=allRemaining?remaining:quantities[id]??0;
      if(q<0||q>remaining||remaining<0)throw StateError('تجاوز الكمية المتاحة للإرجاع');
      if(q!=remaining)full=false;
      final price=RetailRules.minor(row['unit_price'] as num);
      final gross=RetailRules.lineMinor(price,original);
      final discount=RetailRules.minor(row['discount'] as num? ?? 0);
      final tax=RetailRules.minor(row['tax_amount'] as num? ?? 0);
      final lineTotal=RetailRules.minor(row['total_price'] as num);
      if(discount>gross||gross-discount+tax!=lineTotal||(!adjusted&&(discount!=0||tax!=0)))throw StateError('قيمة السطر القديم غير مطابقة');
      invoiceTotal+=lineTotal;invoiceDiscount+=discount;invoiceTax+=tax;
      if(adjusted){
        final snapshots=await tx.query('retail_money_items',where:'sale_item_id=?',whereArgs:[id]);
        if(snapshots.length!=1||snapshots.single['total_minor']!=lineTotal)throw StateError('لقطة السطر غير مطابقة');
      }
      if(q==0)continue;
      final returned=original-remaining;
      final taxPart=InvoiceRules.portion(tax,returned,q,original);
      final amount=InvoiceRules.portion(gross-discount,returned,q,original)+taxPart;
      total+=amount;taxTotal+=taxPart;
      chosen.add({...row,'refund_quantity':q,'refund_minor':amount});
    }
    if(invoiceTotal!=RetailRules.minor(sale['total_amount'] as num)||invoiceDiscount!=RetailRules.minor(sale['discount'] as num? ?? 0)||invoiceTax!=RetailRules.minor(sale['tax_amount'] as num? ?? 0))throw StateError('مجموع الفاتورة الأصلية غير مطابق');
    if(chosen.isEmpty || total>9000000000000 || (!allRemaining && quantities.keys.any((id)=>!rows.any((r)=>r['id']==id))))throw StateError('لا توجد عناصر صالحة للإرجاع');
    final refunded=await tx.rawQuery('SELECT COALESCE(SUM(f.amount_minor),0) AS total FROM retail_refunds f JOIN returns r ON r.id=f.return_id WHERE r.sale_id=?',[saleId]);
    if(total+(refunded.single['total'] as int)>RetailRules.minor(sale['total_amount'] as num))throw StateError('المبلغ يتجاوز الفاتورة');
    final date=DateTime.now().toIso8601String();final businessDate=date.substring(0,10);
    final currency=sale['currency_snapshot'] as String? ?? 'YER';
    final currentCurrency=await tx.query('store_settings',where:'key=?',whereArgs:['default_currency']);
    if(currentCurrency.isNotEmpty && currentCurrency.single['value']!=currency)throw StateError('عملة الفاتورة مختلفة عن عملة الحساب');
    final ret=await tx.insert('returns',{'uuid':uuid.v4(),'sale_id':saleId,'return_date':date,'reason':reason.trim(),'total_refund':total/100,'created_by':actor});
    await tx.insert('retail_refunds',{'request_id':requestId,'return_id':ret,'amount_minor':total,'currency':currency});
    var batchRefundCost=0;
    for(final row in chosen){final q=row['refund_quantity'] as int;final amount=row['refund_minor'] as int;final product=row['product_id'] as int;final p=(await tx.query('products',where:'id=?',whereArgs:[product])).single;final before=p['quantity'] as int;final batchCost=await BatchRepository.restore(tx,product,row['id'] as int,ret,q,before);if(batchCost!=null)batchRefundCost+=batchCost;await tx.insert('return_items',{'uuid':uuid.v4(),'return_id':ret,'product_id':product,'quantity':q,'unit_price':row['unit_price'],'total_price':amount/100});await tx.insert('retail_refund_lines',{'return_id':ret,'sale_item_id':row['id'],'quantity':q,'amount_minor':amount});await tx.update('products',{'quantity':before+q,'updated_at':date,'sync_status':'updated'},where:'id=?',whereArgs:[product]);await tx.insert('inventory_movements',{'uuid':uuid.v4(),'product_id':product,'movement_type':'RETURN','quantity':q,'quantity_before':before,'quantity_after':before+q,'reference_type':'return','reference_id':ret,'reason':reason,'created_by':actor});}
    // Cumulative split keeps all partial refunds within each original tender.
    final Map<String,int> accounts;
    if(credit!=null){
      accounts=await CreditRepository.allocateRefund(tx,credit,ret,total,actor,date);
    }else{
    final already=refunded.single['total'] as int;
    final cashRefund=originalTotal==0?0:InvoiceRules.share(cashPaid,already+total,originalTotal)-InvoiceRules.share(cashPaid,already,originalTotal);
    final walletRefund=total-cashRefund;
    accounts=<String,int>{
      if(method!='wallet') JournalRules.paymentAccount('cash',null):cashRefund,
      if(method!='cash') JournalRules.paymentAccount('wallet',walletId):walletRefund,
    };
    if(cashRefund>0){
      final balance=(await tx.rawQuery("SELECT COALESCE(SUM(CASE WHEN transaction_type IN ('SALE','DEPOSIT','RETURN') THEN amount ELSE -amount END),0) AS balance FROM cashbox_transactions")).single['balance'] as num;
      if(balance+0.0000001<cashRefund/100)throw StateError('رصيد الخزنة غير كاف للمرتجع');
      await tx.insert('cashbox_transactions',{'uuid':uuid.v4(),'transaction_type':'WITHDRAWAL','amount':cashRefund/100,'balance_before':balance,'balance_after':balance-cashRefund/100,'reason':'مرتجع ${sale['invoice_number']}','reference_type':'return','reference_id':ret,'business_date':businessDate,'created_by':actor});
    }
    if(walletRefund>0){
      final wallet=walletId;final w=(await tx.query('wallets',where:'id=? AND is_active=1',whereArgs:[wallet])).single;final balance=w['current_balance'] as num;
      if(balance+0.0000001<walletRefund/100)throw StateError('رصيد المحفظة غير كاف للمرتجع');
      await tx.update('wallets',{'current_balance':balance-walletRefund/100,'updated_at':date,'sync_status':'updated'},where:'id=?',whereArgs:[wallet]);
      await tx.insert('wallet_transactions',{'uuid':uuid.v4(),'wallet_id':wallet,'transaction_type':'debit','amount':walletRefund/100,'balance_before':balance,'balance_after':balance-walletRefund/100,'reference_type':'return','reference_id':ret,'sale_id':saleId,'description':'مرتجع ${sale['invoice_number']}','business_date':businessDate,'created_by':actor});
    }
    }
    // Only reverse COGS for a source sale actually journaled in V8.
    if(journaled){
      var cost=batchRefundCost;
      for(final row in chosen){
        if(await BatchRepository.tracked(tx,row['product_id'] as int))continue;
        final snapshot=(await tx.query('retail_money_items',where:'sale_item_id=?',whereArgs:[row['id']])).single;
        cost+=RetailRules.lineMinor(snapshot['cost_minor'] as int,row['refund_quantity'] as int);
      }
      await JournalRepository.post(tx,source:'return',sourceId:ret,actor:actor,date:businessDate,currency:currency,pairs:JournalRules.settlement(accounts,taxTotal,cost,refund:true));
    }else{
      // Historical original sale has no opening journal. Record only the known payment outflow in suspense.
      await JournalRepository.post(tx,source:'return_legacy',sourceId:ret,actor:actor,date:businessDate,currency:currency,pairs:[for(final entry in accounts.entries)if(entry.value>0)JournalPair(JournalRules.clearing,entry.key,entry.value)]);
    }
    if(full)await tx.update('sales',{'status':'returned','updated_at':date,'sync_status':'updated'},where:'id=?',whereArgs:[saleId]);
    await RetailRepository().audit(tx,actor,'returns',ret,'refund','Invoice ${sale['invoice_number']}: $total minor units');
    return ret;
  }
  Future<List<Map<String,Object?>>> history()async{final d=await db.database;await StoreProvider.requireManager(d);return d.rawQuery('SELECT r.*,s.invoice_number,f.amount_minor,f.currency FROM returns r JOIN sales s ON s.id=r.sale_id JOIN retail_refunds f ON f.return_id=r.id ORDER BY r.id DESC LIMIT 200');}
}
