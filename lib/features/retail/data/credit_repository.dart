import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import '../../../core/rbac/permission.dart';
import '../domain/journal_rules.dart';
import '../domain/retail_rules.dart';
import 'journal_repository.dart';
import 'retail_repository.dart';

/// Terms for a new sale; amounts are integer minor units in the existing store currency.
class CreditTerms {
  final int customerId, cashMinor, walletMinor;
  final int? walletId;
  final String dueDate;
  const CreditTerms({required this.customerId, required this.cashMinor,
    this.walletMinor = 0, this.walletId, required this.dueDate});
  int debt(int total) {
    final date = DateTime.tryParse(dueDate);
    final today = DateTime.now().toIso8601String().substring(0,10);
    if (customerId <= 0 || cashMinor < 0 || walletMinor < 0 ||
        cashMinor + walletMinor >= total ||
        (walletMinor == 0 ? walletId != null : walletId == null || walletId! <= 0) ||
        date == null || dueDate.length != 10 || date.toIso8601String().substring(0,10) != dueDate || dueDate.compareTo(today)<0) {
      throw ArgumentError('بيانات الائتمان أو الاستحقاق غير صالحة');
    }
    return total-cashMinor-walletMinor;
  }
}

class CreditRepository {
  static const _uuid = Uuid();
  final db = DatabaseHelper.instance;
  static const balanceSql = '''
SELECT t.*,d.customer_id,d.remaining_amount,d.paid_amount,d.amount,
 t.initial_minor-COALESCE((SELECT SUM(c.amount_minor) FROM retail_credit_receipts c WHERE c.debt_id=t.debt_id),0)
 -COALESCE((SELECT SUM(a.amount_minor) FROM retail_credit_refund_allocations a WHERE a.debt_id=t.debt_id AND a.account='1100:CUSTOMER:'||d.customer_id),0) AS remaining_minor,
 COALESCE((SELECT SUM(c.amount_minor) FROM retail_credit_receipts c WHERE c.debt_id=t.debt_id),0) AS collected_minor
FROM retail_credit_terms t JOIN customer_debts d ON d.id=t.debt_id
''';
  /// Verify the exact receivable projection, tender allocations and journal net.
  static Future<void> verifyBalances(DatabaseExecutor tx) async {
    final rows=await tx.rawQuery(balanceSql);
    final customers=<int>{};
    for(final row in rows){
      final customer=row['customer_id'] as int,debt=row['debt_id'] as int,sale=row['sale_id'] as int;
      customers.add(customer);
      final remaining=row['remaining_minor'] as int;
      if(remaining<0||RetailRules.minor(row['remaining_amount'] as num)!=remaining||RetailRules.minor(row['paid_amount'] as num)!=row['collected_minor']||RetailRules.minor(row['amount'] as num)!=row['initial_minor'])throw StateError('عدم تطابق مديونية #$debt');
      final totals=(await tx.rawQuery('''SELECT COALESCE((SELECT SUM(amount) FROM payments WHERE sale_id=?),0) AS paid,
 COALESCE((SELECT SUM(amount_minor) FROM retail_credit_refund_allocations WHERE debt_id=?),0) AS allocations,
 COALESCE((SELECT SUM(f.amount_minor) FROM retail_refunds f JOIN returns r ON r.id=f.return_id WHERE r.sale_id=?),0) AS refunds''',[sale,debt,sale])).single;
      if(RetailRules.minor(totals['paid'] as num)!=(row['cash_minor'] as int)+(row['wallet_minor'] as int)+(row['collected_minor'] as int)||totals['allocations']!=totals['refunds'])throw StateError('عدم تطابق دفعات ومرتجعات #$sale');
    }
    for(final id in customers){
      await _customer(tx,id);
      final expected=(await tx.rawQuery('SELECT COALESCE(SUM(remaining_minor),0) AS n FROM ($balanceSql) WHERE customer_id=?',[id])).single['n'];
      final code=JournalRules.receivable(id);
      final actual=(await tx.rawQuery('SELECT COALESCE(SUM(CASE WHEN debit_account=? THEN amount_minor ELSE -amount_minor END),0) AS n FROM retail_journal_pairs WHERE debit_account=? OR credit_account=?',[code,code,code])).single['n'];
      if(expected!=actual)throw StateError('عدم تطابق حساب العميل #$id مع دفتر القيود');
    }
  }
  static Future<Map<String,Object?>?> forSale(DatabaseExecutor tx,int saleId) async {
    // Old FFI fixtures and legacy schema have no new terms table.
    if ((await tx.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name='retail_credit_terms'")).isEmpty) return null;
    final rows=await tx.rawQuery('$balanceSql WHERE t.sale_id=?',[saleId]);
    return rows.isEmpty?null:rows.single;
  }
  static Future<Map<String,Object?>> _customer(DatabaseExecutor tx,int id) async {
    final row=(await tx.query('customers',where:'id=?',whereArgs:[id])).single;
    // Never silently overwrite an unmatched legacy debt aggregate.
    final debts=await tx.query('customer_debts',where:'customer_id=?',whereArgs:[id]);
    final sum=debts.fold<int>(0,(n,r)=>n+RetailRules.minor(r['remaining_amount'] as num? ?? 0));
    if (sum!=RetailRules.minor(row['total_debt'] as num? ?? 0)) throw StateError('رصيد العميل التاريخي غير مطابق؛ يلزم تسوية قبل الائتمان');
    return row;
  }
  static Future<Map<String,Object?>> validateNew(DatabaseExecutor tx,CreditTerms terms,int debt) async {
    await RetailRepository.require(tx,Permission.viewCustomers);
    await RetailRepository.require(tx,Permission.createCreditSale);
    final customer=await _customer(tx,terms.customerId);
    if(customer['is_active']!=1)throw StateError('العميل غير نشط');
    final limits=await tx.query('retail_credit_limits',where:'customer_id=?',whereArgs:[terms.customerId]);
    final outstanding=RetailRules.minor(customer['total_debt'] as num? ?? 0);
    if(limits.isEmpty || outstanding+debt>(limits.single['limit_minor'] as int))throw StateError('الحد الائتماني غير كاف؛ اضبطه من قسم العملاء');
    if(terms.walletId!=null && (await tx.query('wallets',where:'id=? AND is_active=1',whereArgs:[terms.walletId])).isEmpty)throw StateError('المحفظة غير متاحة');
    return customer;
  }
  static Future<void> open(DatabaseExecutor tx,int saleId,CreditTerms terms,int debt,String currency,int total,Map<String,Object?> customer) async {
    final id=await tx.insert('customer_debts',{'uuid':_uuid.v4(),'customer_id':terms.customerId,'sale_id':saleId,'amount':debt/100,'remaining_amount':debt/100,'paid_amount':0,'due_date':terms.dueDate,'status':'pending'});
    await tx.insert('retail_credit_terms',{'debt_id':id,'sale_id':saleId,'currency':currency,'initial_minor':debt,'cash_minor':terms.cashMinor,'wallet_minor':terms.walletMinor,'wallet_id':terms.walletId,'due_date':terms.dueDate});
    await tx.update('customers',{'total_debt':(RetailRules.minor(customer['total_debt'] as num? ?? 0)+debt)/100,'total_purchases':(RetailRules.minor(customer['total_purchases'] as num? ?? 0)+total)/100,'updated_at':DateTime.now().toIso8601String()},where:'id=?',whereArgs:[terms.customerId]);
  }
  static Future<void> _refresh(DatabaseExecutor tx,Map<String,Object?> old,int reduction,{int returnTotal=0}) async {
    final id=old['customer_id'] as int;
    final customer=await _customer(tx,id);
    final before=old['remaining_minor'] as int;
    if(before<reduction || RetailRules.minor(old['remaining_amount'] as num)!=before)throw StateError('رصيد المديونية غير مطابق');
    final updated=(await forSale(tx,old['sale_id'] as int))!;
    final left=updated['remaining_minor'] as int;
    if(left!=before-reduction || left<0)throw StateError('تسوية غير متوازنة');
    final date=DateTime.now().toIso8601String();
    await tx.update('customer_debts',{'remaining_amount':left/100,'paid_amount':(updated['collected_minor'] as int)/100,'status':left==0?'paid':'partial','updated_at':date},where:'id=?',whereArgs:[old['debt_id']]);
    final purchases=RetailRules.minor(customer['total_purchases'] as num? ?? 0);
    if(purchases<returnTotal)throw StateError('إجمالي مشتريات العميل غير مطابق');
    await tx.update('customers',{'total_debt':(RetailRules.minor(customer['total_debt'] as num? ?? 0)-reduction)/100,'total_purchases':(purchases-returnTotal)/100,'updated_at':date},where:'id=?',whereArgs:[id]);
    await tx.update('sales',{'payment_status':left==0?'paid':'partial','updated_at':date},where:'id=?',whereArgs:[old['sale_id']]);
  }
  Future<void> setLimit(int customerId,int limit) => db.transaction((tx)=>postLimit(tx,customerId,limit));
  static Future<void> postLimit(DatabaseExecutor tx,int customerId,int limit) async {
    final actor=await StoreProvider.requireManager(tx);
    if(limit<0||limit>9000000000000)throw ArgumentError('حد غير صالح');
    await _customer(tx,customerId);
    await tx.insert('retail_credit_limits',{'customer_id':customerId,'limit_minor':limit},conflictAlgorithm:ConflictAlgorithm.replace);
    await RetailRepository().audit(tx,actor,'customers',customerId,'update','Credit limit: $limit minor');
  }
  static const reportSql = """
SELECT currency,COALESCE(SUM(remaining_minor),0) AS outstanding_minor,
 COALESCE(SUM(CASE WHEN due_date<? THEN remaining_minor ELSE 0 END),0) AS overdue_minor
FROM ($balanceSql) GROUP BY currency ORDER BY currency
""";
  static Future<List<Map<String,Object?>>> report(DatabaseExecutor tx) async {
    await StoreProvider.requireManager(tx);
    return tx.rawQuery(reportSql,[DateTime.now().toIso8601String().substring(0,10)]);
  }
  Future<List<Map<String,Object?>>> customers() async {
    final d=await db.database;await RetailRepository.require(d,Permission.viewCustomers);
    return d.rawQuery('SELECT c.id,c.full_name,c.total_debt,COALESCE(l.limit_minor,0) AS limit_minor FROM customers c LEFT JOIN retail_credit_limits l ON l.customer_id=c.id WHERE c.is_active=1 ORDER BY c.full_name');
  }
  Future<List<Map<String,Object?>>> debts(int customerId) async {
    final d=await db.database;await RetailRepository.require(d,Permission.viewCustomers);
    return d.rawQuery('$balanceSql WHERE d.customer_id=? ORDER BY t.due_date,t.debt_id',[customerId]);
  }
  Future<List<Map<String,Object?>>> history(int customerId) async {
    final d=await db.database;await RetailRepository.require(d,Permission.viewCustomers);
    return d.rawQuery('''SELECT j.business_date,j.source_type,j.source_id,j.currency,p.amount_minor,
 CASE WHEN p.debit_account=? THEN 'debit' ELSE 'credit' END AS direction
 FROM retail_journals j JOIN retail_journal_pairs p ON p.journal_id=j.id
 WHERE p.debit_account=? OR p.credit_account=? ORDER BY j.id DESC,p.line_no DESC''',List.filled(3,JournalRules.receivable(customerId)));
  }
  Future<int> collect(int saleId,String requestId,int amount,{int? walletId}) => db.transaction((tx)=>postCollection(tx,saleId,requestId,amount,walletId:walletId));
  static Future<int> postCollection(DatabaseExecutor tx,int saleId,String requestId,int amount,{int? walletId}) async {
    await RetailRepository.require(tx,Permission.viewCustomers);
    final actor=await RetailRepository.require(tx,Permission.collectCustomerDebt);
    if(requestId.trim().isEmpty||amount<=0||amount>9000000000000)throw ArgumentError('مبلغ أو مرجع غير صالح');
    final prior=await tx.rawQuery('SELECT c.*,t.sale_id,p.wallet_id FROM retail_credit_receipts c JOIN retail_credit_terms t ON t.debt_id=c.debt_id JOIN payments p ON p.id=c.payment_id WHERE c.request_id=?',[requestId]);
    if(prior.isNotEmpty){final r=prior.single;if(r['sale_id']!=saleId||r['amount_minor']!=amount||r['wallet_id']!=walletId||r['actor_id']!=actor)throw StateError('مرجع قبض مستخدم لعملية أخرى');return r['id'] as int;}
    final terms=await forSale(tx,saleId);
    if(terms==null||amount>(terms['remaining_minor'] as int))throw StateError('السداد يتجاوز المديونية المتاحة');
    final currency=terms['currency'] as String;
    if(currency!=await JournalRepository.currency(tx))throw StateError('عملة الحساب مختلفة');
    final date=DateTime.now().toIso8601String(),day=date.substring(0,10);
    final method=walletId==null?'cash':'wallet';
    final pid=await tx.insert('payments',{'uuid':_uuid.v4(),'sale_id':saleId,'payment_method':method,'wallet_id':walletId,'amount':amount/100,'created_at':date});
    final id=await tx.insert('retail_credit_receipts',{'request_id':requestId,'debt_id':terms['debt_id'],'payment_id':pid,'amount_minor':amount,'actor_id':actor,'business_date':day,'created_at':date});
    await moveMoney(tx,actor:actor,saleId:saleId,reference:'customer_receipt',referenceId:id,account:JournalRules.paymentAccount(method,walletId),amount:amount,refund:false,date:date);
    await JournalRepository.post(tx,source:'customer_receipt',sourceId:id,actor:actor,date:day,currency:currency,pairs:[JournalPair(JournalRules.paymentAccount(method,walletId),JournalRules.receivable(terms['customer_id'] as int),amount)]);
    await _refresh(tx,terms,amount);
    await RetailRepository().audit(tx,actor,'customer_debts',terms['debt_id'] as int,'update','Receipt $id: $amount minor');
    return id;
  }
  static Future<void> moveMoney(DatabaseExecutor tx,{required int actor,required int saleId,required String reference,required int referenceId,required String account,required int amount,required bool refund,required String date}) async {
    if(amount<=0)return;
    final day=date.substring(0,10),delta=refund?-amount:amount;
    if(account==JournalRules.paymentAccount('cash',null)){
      final before=(await tx.rawQuery("SELECT COALESCE(SUM(CASE WHEN transaction_type IN ('SALE','DEPOSIT','RETURN') THEN amount ELSE -amount END),0) AS balance FROM cashbox_transactions")).single['balance'] as num;
      if(refund&&before+0.0000001<amount/100)throw StateError('رصيد الخزنة غير كاف');
      await tx.insert('cashbox_transactions',{'uuid':_uuid.v4(),'transaction_type':refund?'WITHDRAWAL':'DEPOSIT','amount':amount/100,'balance_before':before,'balance_after':before+delta/100,'reason':'$reference #$referenceId','reference_type':reference,'reference_id':referenceId,'business_date':day,'created_by':actor});
    }else{
      final walletId=int.parse(account.split(':').last);
      if(account!=JournalRules.paymentAccount('wallet',walletId))throw StateError('حساب دفع غير صالح');
      final wallet=(await tx.query('wallets',where:'id=? AND is_active=1',whereArgs:[walletId])).single;
      final before=wallet['current_balance'] as num;
      if(refund&&before+0.0000001<amount/100)throw StateError('رصيد المحفظة غير كاف');
      await tx.update('wallets',{'current_balance':before+delta/100,'updated_at':date,'sync_status':'updated'},where:'id=?',whereArgs:[walletId]);
      await tx.insert('wallet_transactions',{'uuid':_uuid.v4(),'wallet_id':walletId,'transaction_type':refund?'debit':'credit','amount':amount/100,'balance_before':before,'balance_after':before+delta/100,'reference_type':reference,'reference_id':referenceId,'sale_id':saleId,'description':'$reference #$referenceId','business_date':day,'created_by':actor});
    }
  }
  /// Cancel unpaid principal first, then refund collected tenders (cash first, then wallet ID).
  static Future<Map<String,int>> allocateRefund(DatabaseExecutor tx,Map<String,Object?> terms,int returnId,int total,int actor,String date) async {
    final saleId=terms['sale_id'] as int,debtId=terms['debt_id'] as int;
    final debt=terms['remaining_minor'] as int;
    if(debt<0)throw StateError('مديونية غير صالحة');
    final cancel=total<debt?total:debt;
    final accounts=<String,int>{if(cancel>0)JournalRules.receivable(terms['customer_id'] as int):cancel};
    var pending=total-cancel;
    final payments=await tx.query('payments',where:'sale_id=?',whereArgs:[saleId]);
    final paid=<String,int>{};
    for(final p in payments){final key=JournalRules.paymentAccount(p['payment_method'] as String,p['wallet_id'] as int?);paid.update(key,(v)=>v+RetailRules.minor(p['amount'] as num),ifAbsent:()=>RetailRules.minor(p['amount'] as num));}
    final keys=paid.keys.toList()..sort();
    for(final key in keys){
      final previous=(await tx.rawQuery('SELECT COALESCE(SUM(amount_minor),0) AS n FROM retail_credit_refund_allocations WHERE debt_id=? AND account=?',[debtId,key])).single['n'] as int;
      final available=paid[key]!-previous;
      if(available<0)throw StateError('تسوية دفع غير مطابقة');
      final take=pending<available?pending:available;
      if(take>0){accounts[key]=take;pending-=take;await moveMoney(tx,actor:actor,saleId:saleId,reference:'return',referenceId:returnId,account:key,amount:take,refund:true,date:date);}
    }
    if(pending!=0)throw StateError('مبلغ المرتجع يتجاوز المبالغ المقبوضة');
    for(final entry in accounts.entries){await tx.insert('retail_credit_refund_allocations',{'return_id':returnId,'debt_id':debtId,'account':entry.key,'amount_minor':entry.value});}
    await _refresh(tx,terms,cancel,returnTotal:total);
    return accounts;
  }
}
