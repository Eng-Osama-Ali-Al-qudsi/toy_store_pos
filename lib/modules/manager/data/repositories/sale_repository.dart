import '../../../../features/retail/data/credit_repository.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../features/retail/domain/invoice_rules.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../core/store/receipt_presentation.dart';
import '../../../../features/retail/data/batch_repository.dart';
import '../../../../features/retail/data/journal_repository.dart';
import '../../../../features/retail/domain/journal_rules.dart';
import '../../../../features/retail/data/refund_repository.dart';
import '../../../../features/retail/data/retail_repository.dart';
import '../../../../features/retail/domain/retail_rules.dart';
import '../../../../core/rbac/permission.dart';
import '../../../../core/auth/session_manager.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/sale_model.dart';
import '../models/sale_item_model.dart';

class SaleRepository {
  final DatabaseHelper _dbHelper;
  SaleRepository(this._dbHelper);

  // ===== توليد رقم فاتورة =====
  Future<String> generateInvoiceNumber() async {
    final today = DateTime.now();
    final dateStr = '${today.year}${today.month.toString().padLeft(2, '0')}${today.day.toString().padLeft(2, '0')}';

    final result = await _dbHelper.rawQuery(
      'SELECT COALESCE(MAX(CAST(substr(invoice_number,14) AS INTEGER)),0) as count FROM ${DatabaseConstants.tableSales} WHERE invoice_number LIKE ?',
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
    int? cashMinor,
    String? heldCartId,
    CreditTerms? credit,
  }) async {
    final sessionUuid = await SessionManager.instance.getSessionToken();
    if (sessionUuid == null) throw StateError('يلزم تسجيل الدخول');
    return _dbHelper.transaction((txn) => postSale(txn, sale: sale, saleItems: saleItems,
        sessionUuid: sessionUuid, walletId: walletId, cashMinor: cashMinor, heldCartId: heldCartId, credit: credit));
  }

  /// The production transaction body is also called by FFI integration tests.
  static Future<int> postSale(DatabaseExecutor txn, {
    required SaleModel sale, required List<SaleItemModel> saleItems,
    required String sessionUuid, int? walletId, int? cashMinor, String? heldCartId, CreditTerms? credit,
  }) async {
    const uuid = Uuid();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (sale.invoiceNumber.trim().isEmpty || saleItems.isEmpty ||
        saleItems.any((item) => item.quantity <= 0 || item.quantity > 2147483647) ||
        !['cash', 'wallet','mixed'].contains(sale.paymentMethod) ||
        (credit == null ? sale.paymentStatus != 'paid' : sale.paymentMethod != 'mixed' || sale.customerId != credit.customerId || !['partial','pending'].contains(sale.paymentStatus) || sale.uuid.isEmpty) || sale.status != 'completed') {
      throw ArgumentError('بيانات البيع أو الدفع غير صالحة');
    }
    final totalMinor = RetailRules.minor(sale.totalAmount);
    final debt = credit?.debt(totalMinor) ?? 0;
    final cash = credit?.cashMinor ?? (sale.paymentMethod == 'cash' ? totalMinor : sale.paymentMethod == 'mixed' ? cashMinor ?? -1 : 0);
    final wallet = credit?.walletMinor ?? (totalMinor - cash);
    if (credit != null && (cashMinor != null || walletId != credit.walletId || sale.paymentStatus != (cash+wallet==0?'pending':'partial'))) {
      throw ArgumentError('تسوية الائتمان غير صالحة');
    }
    if (credit == null && ((sale.paymentMethod == 'mixed' && (cash <= 0 || wallet <= 0)) ||
        (sale.paymentMethod == 'cash' && walletId != null) ||
        (sale.paymentMethod != 'cash' && (walletId == null || walletId <= 0)) ||
        (sale.paymentMethod != 'mixed' && cashMinor != null))) {
      throw ArgumentError('توزيع الدفع غير صالح');
    }
    final paymentAccounts = <String,int>{
      if (credit == null ? sale.paymentMethod != 'wallet' : cash>0) JournalRules.paymentAccount('cash',null):cash,
      if (credit == null ? sale.paymentMethod != 'cash' : wallet>0) JournalRules.paymentAccount('wallet',walletId):wallet,
      if (credit != null) JournalRules.receivable(credit.customerId):debt,
    };
    final discountMinor = RetailRules.minor(sale.discount);
    final taxMinor = RetailRules.minor(sale.taxAmount);
    final gross = [for (final item in saleItems)
      RetailRules.lineMinor(RetailRules.minor(item.unitPrice), item.quantity)];
    final allocations = InvoiceRules.allocate(gross, discountMinor, taxMinor);
    if (gross.fold<int>(0, (sum, n) => sum + n) != RetailRules.minor(sale.subtotal) ||
        allocations.fold<int>(0, (sum, line) => sum + line.total) != totalMinor) {
      throw ArgumentError('إجمالي الفاتورة غير مطابق للعناصر');
    }
    for (var i = 0; i < saleItems.length; i++) {
      final item = saleItems[i], line = allocations[i];
      if (RetailRules.minor(item.discount) != line.discount ||
          RetailRules.minor(item.taxAmount) != line.tax ||
          RetailRules.minor(item.totalPrice) != line.total) {
        throw ArgumentError('توزيع الخصم أو الضريبة غير مطابق');
      }
    }
      final actor = await RetailRepository.require(txn, Permission.createSale);
      if (actor != sale.soldBy) throw StateError('هوية البائع غير مطابقة');
      if (credit != null) {
        await RetailRepository.require(txn, Permission.viewCustomers);
        await RetailRepository.require(txn, Permission.createCreditSale);
      }
      if (discountMinor > 0 || taxMinor > 0) {
        await RetailRepository.require(txn, Permission.applyDiscount);
      }
      // A retry with the same stable request UUID may return only an identical committed sale.
      if(sale.uuid.isNotEmpty){
        final prior=await txn.query('sales',where:'uuid=?',whereArgs:[sale.uuid]);
        if(prior.isNotEmpty){
          final old=prior.single,id=prior.single['id'] as int;
          final oldLines=await txn.query('sale_items',where:'sale_id=?',whereArgs:[id],orderBy:'id');
          final paid=await txn.query('payments',where:'sale_id=?',whereArgs:[id]);
          final journal=await txn.query('retail_journals',where:'source_type=? AND source_id=?',whereArgs:['sale',id]);
          final priorTerms=await CreditRepository.forSale(txn,id);
          final sameTender=credit==null ? priorTerms==null&&paid.length==paymentAccounts.length&&paid.every((r)=>paymentAccounts[JournalRules.paymentAccount(r['payment_method'] as String,r['wallet_id'] as int?)]==RetailRules.minor(r['amount'] as num))&&paid.map((r)=>r['payment_method']).toSet().length==paymentAccounts.length : priorTerms!=null&&priorTerms['customer_id']==credit.customerId&&priorTerms['initial_minor']==debt&&priorTerms['cash_minor']==cash&&priorTerms['wallet_minor']==wallet&&priorTerms['wallet_id']==walletId&&priorTerms['due_date']==credit.dueDate;
          var same=old['sold_by']==actor&&old['invoice_number']==sale.invoiceNumber&&old['payment_method']==sale.paymentMethod&&old['status']=='completed'&&RetailRules.minor(old['total_amount'] as num)==totalMinor&&RetailRules.minor(old['discount'] as num? ?? 0)==discountMinor&&RetailRules.minor(old['tax_amount'] as num? ?? 0)==taxMinor&&oldLines.length==saleItems.length&&sameTender&&journal.length==1;
          if(same){for(var i=0;i<saleItems.length;i++){final line=oldLines[i],requested=saleItems[i];if(line['product_id']!=requested.productId||line['quantity']!=requested.quantity||RetailRules.minor(line['unit_price'] as num)!=RetailRules.minor(requested.unitPrice)||RetailRules.minor(line['discount'] as num? ?? 0)!=RetailRules.minor(requested.discount)||RetailRules.minor(line['tax_amount'] as num? ?? 0)!=RetailRules.minor(requested.taxAmount)){same=false;break;}}}
          if(!same)throw StateError('معرّف عملية مستخدم لفاتورة مختلفة أو غير مكتملة');
          return id;
        }
      }
      if(heldCartId!=null && (await txn.query('retail_held_carts',where:'id=? AND user_id=?',whereArgs:[heldCartId,actor])).isEmpty)throw StateError('السلة المعلقة غير متاحة أو تمت تسويتها');
      final users = await txn.query('users', where: 'id = ? AND uuid = ? AND is_active = 1', whereArgs: [sale.soldBy, sessionUuid]);
      if (users.isEmpty) throw StateError('المستخدم غير مصرح له');
      final rows = await txn.query('store_settings');
      final settings = {for (final row in rows) row['key'] as String: row['value'] as String? ?? ''};
      if (credit == null ? sale.paymentMethod != 'cash' : wallet>0) {
        final wallets = await txn.query('wallets', where: 'id = ? AND is_active = 1', whereArgs: [walletId]);
        if (wallets.isEmpty) throw StateError('المحفظة غير متاحة');
      } else if (walletId != null) { throw ArgumentError('الدفع النقدي لا يقبل محفظة'); }
      final customer=credit==null?null:await CreditRepository.validateNew(txn,credit,debt);
      final saleWithUuid = sale.copyWith(
        customerName: customer?['full_name'] as String?,
        customerPhone: customer?['phone'] as String?,
        uuid: sale.uuid.isEmpty ? uuid.v4() : sale.uuid,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // ✅ 1. إدراج البيع
      final saleId = await txn.insert(
        DatabaseConstants.tableSales,
        {
          ...saleWithUuid.toDatabaseMap(),
          'business_date': today,
          'store_name_snapshot': settings['store_name'],
          'store_phone_snapshot': settings['store_phone'],
          'store_address_snapshot': settings['store_address'],
          'store_tax_snapshot': settings['store_tax_number'],
          'currency_snapshot': settings['default_currency'] ?? 'YER',
          ...await ReceiptPresentation.capture(txn, settings),
        },
      );

      await txn.insert('retail_money_sales', {'sale_id':saleId,'total_minor':totalMinor,'scale':2,'currency':settings['default_currency'] ?? 'YER'});
      var journalCost = 0;
      // ✅ 2. إضافة عناصر البيع + تحديث المخزون
      for (var index = 0; index < saleItems.length; index++) {
        final item = saleItems[index];
        final allocation = allocations[index];
        final itemWithSaleId = item.copyWith(
          uuid: uuid.v4(),
          saleId: saleId,
        );
        // ✅ تحديث المخزون مع فحص الكمية
        final products = await txn.query(
          DatabaseConstants.tableProducts,
          where: 'id = ?',
          whereArgs: [item.productId],
        );

        if (products.isEmpty || products.first['is_active'] != 1) throw StateError('المنتج غير متاح');
        if (products.isNotEmpty) {
          final product = products.first;
          final salePrice = (product['sale_price'] as num).toDouble();
          final cost = (product['purchase_price'] as num).toDouble();
          if (!cost.isFinite || cost < 0 || !salePrice.isFinite || salePrice < 0) throw StateError('سعر المنتج غير صالح');
          if (users.first['role'] != 'manager' && settings['allow_price_override'] != 'true' && (item.unitPrice - salePrice).abs() > 0.005) {
            throw StateError('غير مصرح بتغيير سعر المنتج');
          }
          final priceMinor = RetailRules.minor(item.unitPrice);
          final costMinor = RetailRules.minor(cost);
          final lineMinor = allocation.total;

          final itemId = await txn.insert(DatabaseConstants.tableSaleItems, {
            ...itemWithSaleId.toDatabaseMap(),
            'product_name_snapshot': product['name'],
            'purchase_price_at_sale': cost,
            'profit_amount': (allocation.revenue - RetailRules.lineMinor(costMinor,item.quantity)) / 100,
          });
          await txn.insert('retail_money_items', {'sale_item_id':itemId,'price_minor':priceMinor,'cost_minor':costMinor,'total_minor':lineMinor});
          final currentQuantity = products.first['quantity'] as int? ?? 0;

          // ✅ فحص: منع البيع أكثر من المتوفر
          if (currentQuantity < item.quantity) {
            throw Exception(
              'الكمية غير كافية للمنتج. المتوفر: $currentQuantity، المطلوب: ${item.quantity}',
            );
          }

          final newQuantity = currentQuantity - item.quantity;
          final batchCost=await BatchRepository.sell(txn,item.productId,itemId,item.quantity,currentQuantity);
          final actualCost=batchCost??RetailRules.lineMinor(costMinor,item.quantity);
          journalCost+=actualCost;
          if(journalCost>9000000000000)throw StateError('تكلفة الفاتورة كبيرة جدًا');
          await txn.update('retail_money_items',{'cost_total_minor':actualCost},where:'sale_item_id=?',whereArgs:[itemId]);
          if(batchCost!=null){
            await txn.update('sale_items',{'purchase_price_at_sale':actualCost/100/item.quantity,'profit_amount':(allocation.revenue-actualCost)/100},where:'id=?',whereArgs:[itemId]);
          }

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
              'uuid': uuid.v4(),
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

      // Persist exactly the actual payment components in the original payments table.
      for (final method in ['cash','wallet']) {
        if (credit != null ? (method=='cash'?cash:wallet)==0 : sale.paymentMethod != 'mixed' && sale.paymentMethod != method) continue;
        await txn.insert(DatabaseConstants.tablePayments, {
          'uuid':uuid.v4(), 'sale_id':saleId, 'payment_method':method,
          'wallet_id':method=='wallet'?walletId:null,
          'amount':(method=='cash'?cash:wallet)/100,
          'created_at':DateTime.now().toIso8601String(), 'sync_status':'pending',
        });
      }

      // ✅ 4. معالجة الدفع حسب الطريقة
      if (credit == null ? sale.paymentMethod != 'wallet' : cash>0) {
        // ✅ 4.a نقداً → إيداع في الخزنة
        final balanceResult = await txn.rawQuery(
          'SELECT COALESCE(SUM(CASE WHEN transaction_type IN ("SALE", "DEPOSIT", "RETURN") THEN amount ELSE -amount END), 0) as balance FROM ${DatabaseConstants.tableCashboxTransactions}',
        );
        final currentBalance = (balanceResult.first['balance'] as num?)?.toDouble() ?? 0;

        await txn.insert(
          DatabaseConstants.tableCashboxTransactions,
          {
            'uuid': uuid.v4(),
            'transaction_type': 'SALE',
            'amount': cash / 100,
            'balance_before': currentBalance,
            'balance_after': currentBalance + cash / 100,
            'reason': 'بيع - فاتورة ${sale.invoiceNumber}',
            'reference_type': 'sale',
            'reference_id': saleId,
            'business_date': today,
            'created_by': sale.soldBy,
            'created_at': DateTime.now().toIso8601String(),
            'sync_status': 'pending',
          },
        );
      }
      if ((credit == null ? sale.paymentMethod != 'cash' : wallet>0) && walletId != null) {
        // ✅ 4.b محفظة → زيادة رصيد المحفظة
        final walletResult = await txn.query(
          DatabaseConstants.tableWallets,
          where: 'id = ?',
          whereArgs: [walletId],
        );

        if (walletResult.isNotEmpty) {
          final currentWalletBalance = (walletResult.first['current_balance'] as num?)?.toDouble() ?? 0;
          final newWalletBalance = currentWalletBalance + wallet / 100;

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
              'uuid': uuid.v4(),
              'wallet_id': walletId,
              'transaction_type': 'credit',
              'amount': wallet / 100,
              'balance_before': currentWalletBalance,
              'balance_after': newWalletBalance,
              'reference_type': 'sale',
              'reference_id': saleId,
              'sale_id': saleId,
              'description': 'بيع - فاتورة ${sale.invoiceNumber}',
              'business_date': today,
              'created_by': sale.soldBy,
              'created_at': DateTime.now().toIso8601String(),
              'sync_status': 'pending',
            },
          );
        }
      }

      if(credit!=null)await CreditRepository.open(txn,saleId,credit,debt,settings['default_currency'] ?? 'YER',totalMinor,customer!);
      await JournalRepository.post(txn, source:'sale', sourceId:saleId, actor:actor, date:today, currency:settings['default_currency'] ?? 'YER', pairs:JournalRules.settlement(paymentAccounts,taxMinor,journalCost));
      await RetailRepository().audit(txn,actor,'sales',saleId,'create','Invoice ${sale.invoiceNumber}; total $totalMinor; discount $discountMinor; tax $taxMinor');
      if(heldCartId!=null)await txn.delete('retail_held_carts',where:'id=? AND user_id=?',whereArgs:[heldCartId,actor]);
      return saleId;
  }

  Future<void> _requireOwnOrManager(int userId) async {
    final d=await _dbHelper.database;
    final actor=await RetailRepository.require(d,Permission.viewOwnSales);
    if(actor!=userId)await StoreProvider.requireManager(d);
  }
  Future<List<Map<String,dynamic>>> _redactCost(List<Map<String,dynamic>> rows) async {
    try{await RetailRepository.require(await _dbHelper.database,Permission.viewPurchasePrice);return rows;}on StateError{return rows.map((row)=>Map<String,dynamic>.from(row)..remove('purchase_price_at_sale')..remove('profit_amount')).toList();}
  }
  Future<void> _requireSaleRead(int saleId) async {
    final d=await _dbHelper.database;
    final actor=await RetailRepository.require(d,Permission.viewInvoices);
    final rows=await d.query('sales',columns:['sold_by'],where:'id=?',whereArgs:[saleId]);
    if(rows.isEmpty)throw StateError('الفاتورة غير موجودة');
    if(rows.single['sold_by']!=actor)await StoreProvider.requireManager(d);
  }
  Future<List<Map<String,dynamic>>> getSaleItemsWithProductDetails(int saleId) async {
    await _requireSaleRead(saleId);
    final rows=await _dbHelper.rawQuery('SELECT si.*,COALESCE(si.product_name_snapshot,p.name) AS product_name,p.sku AS product_sku,p.barcode AS product_barcode FROM sale_items si LEFT JOIN products p ON p.id=si.product_id WHERE si.sale_id=? ORDER BY si.id',[saleId]);
    return _redactCost(rows);
  }

  // ===== جلب المبيعات حسب التاريخ =====
  Future<List<Map<String, dynamic>>> getSalesByDate(DateTime date) async {
    await StoreProvider.requireManager(await _dbHelper.database);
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
    await _requireOwnOrManager(userId);
    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      where: 'sold_by = ? AND status = ?',
      whereArgs: [userId, 'completed'],
      orderBy: 'sale_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllSales() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      orderBy: 'sale_date DESC',
      limit: 100,
    );
  }

  Future<List<Map<String,dynamic>>> _withCredit(List<Map<String,dynamic>> rows) async {
    final d=await _dbHelper.database;
    final terms=<Map<String,Object?>>[];
    for(var start=0;start<rows.length;start+=500){
      final ids=rows.skip(start).take(500).map((row)=>row['id']).toList();
      terms.addAll(await d.rawQuery('${CreditRepository.balanceSql} WHERE t.sale_id IN (${List.filled(ids.length, "?").join(",")})',ids));
    }
    final byId={for(final row in terms)row['sale_id']:row};
    return [for(final row in rows){...row,if(byId.containsKey(row['id'])) 'credit_terms':byId[row['id']]}];
  }

  Future<List<Map<String, dynamic>>> getAllSalesWithDetails() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final rows = await _dbHelper.rawQuery('''
      SELECT 
        s.*,
        (SELECT COALESCE(SUM(amount),0) FROM payments WHERE sale_id=s.id AND payment_method='cash') AS cash_paid,
        (SELECT COALESCE(SUM(amount),0) FROM payments WHERE sale_id=s.id AND payment_method='wallet') AS wallet_paid,
        u.full_name as worker_name,
        u.username as worker_username,
        w.name as wallet_name,
        w.wallet_number as wallet_number
      FROM ${DatabaseConstants.tableSales} s
      LEFT JOIN ${DatabaseConstants.tableUsers} u ON s.sold_by = u.id
      LEFT JOIN ${DatabaseConstants.tablePayments} p ON p.id = (SELECT MIN(p2.id) FROM payments p2 WHERE p2.sale_id=s.id AND p2.payment_method='wallet')
      LEFT JOIN ${DatabaseConstants.tableWallets} w ON p.wallet_id = w.id
      ORDER BY s.sale_date DESC
      LIMIT 200
    ''');
    return _withCredit(rows);
  }

  Future<List<Map<String, dynamic>>> getSalesByUserWithDetails(int userId) async {
    await _requireOwnOrManager(userId);
    final rows = await _dbHelper.rawQuery('''
      SELECT 
        s.*,
        (SELECT COALESCE(SUM(amount),0) FROM payments WHERE sale_id=s.id AND payment_method='cash') AS cash_paid,
        (SELECT COALESCE(SUM(amount),0) FROM payments WHERE sale_id=s.id AND payment_method='wallet') AS wallet_paid,
        u.full_name as worker_name,
        w.name as wallet_name,
        w.wallet_number as wallet_number
      FROM ${DatabaseConstants.tableSales} s
      LEFT JOIN ${DatabaseConstants.tableUsers} u ON s.sold_by = u.id
      LEFT JOIN ${DatabaseConstants.tablePayments} p ON p.id = (SELECT MIN(p2.id) FROM payments p2 WHERE p2.sale_id=s.id AND p2.payment_method='wallet')
      LEFT JOIN ${DatabaseConstants.tableWallets} w ON p.wallet_id = w.id
      WHERE s.sold_by = ?
      ORDER BY s.sale_date DESC
    ''', [userId]);
    return _withCredit(rows);
  }

  Future<Map<String, dynamic>?> getSaleById(int id) async {
    await _requireSaleRead(id);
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
    await _requireSaleRead(saleId);
    return _redactCost(await _dbHelper.query(DatabaseConstants.tableSaleItems,where:'sale_id=?',whereArgs:[saleId]));
  }

  Future<double> getTotalSalesByDate(DateTime date) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final result = await _dbHelper.rawQuery(
      'SELECT COALESCE(SUM(total_amount - COALESCE((SELECT SUM(rf.amount_minor)/100.0 FROM returns r JOIN retail_refunds rf ON rf.return_id=r.id WHERE r.sale_id=sales.id),0)), 0) as total FROM ${DatabaseConstants.tableSales} WHERE sale_date BETWEEN ? AND ? AND status = ?',
      [startDate.toIso8601String(), endDate.toIso8601String(), 'completed'],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<double> getTotalProfitByDate(DateTime date) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final result = await _dbHelper.rawQuery('''
      SELECT COALESCE(SUM(si.profit_amount - COALESCE((SELECT SUM(l.amount_minor/100.0-COALESCE((SELECT SUM(br.quantity*b.cost_minor)/100.0 FROM retail_batch_returns br JOIN retail_batches b ON b.id=br.batch_id WHERE br.return_id=l.return_id AND br.sale_item_id=l.sale_item_id),(SELECT l.quantity*m.cost_minor/100.0 FROM retail_money_items m WHERE m.sale_item_id=si.id),l.quantity*COALESCE(si.purchase_price_at_sale,0))) FROM retail_refund_lines l WHERE l.sale_item_id=si.id),0) + COALESCE((SELECT ((CAST(ROUND(COALESCE(si.tax_amount,0)*100) AS INTEGER) / si.quantity) * SUM(l.quantity) + ((CAST(ROUND(COALESCE(si.tax_amount,0)*100) AS INTEGER) % si.quantity) * SUM(l.quantity)) / si.quantity) / 100.0 FROM retail_refund_lines l WHERE l.sale_item_id=si.id AND si.quantity>0),0)), 0) as total_profit
      FROM ${DatabaseConstants.tableSaleItems} si
      INNER JOIN ${DatabaseConstants.tableSales} s ON si.sale_id = s.id
      WHERE s.sale_date BETWEEN ? AND ? AND s.status = 'completed'
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    return (result.first['total_profit'] as num?)?.toDouble() ?? 0;
  }

  Future<int> getSalesCountByDate(DateTime date) async {
    await StoreProvider.requireManager(await _dbHelper.database);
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
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.query(
      DatabaseConstants.tableSales,
      where: 'sale_date BETWEEN ? AND ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'sale_date DESC',
    );
  }

  Future<int> cancelSale(int saleId, String reason) async {
    await RefundRepository().refund(saleId: saleId, requestId: 'cancel-$saleId', quantities: {}, reason: reason, allRemaining: true);
    return 1;
  }
}
