import 'package:sqflite/sqflite.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../features/retail/data/retail_repository.dart';
import '../../../../features/retail/domain/retail_rules.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/supplier_model.dart';

class SupplierRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  SupplierRepository(this._dbHelper);

  // ✅ جلب كل الموردين
  Future<List<SupplierModel>> getAllSuppliers() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      orderBy: 'name ASC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ الموردين النشطين فقط
  Future<List<SupplierModel>> getActiveSuppliers() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: 'is_active = 1',
      orderBy: 'name ASC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ الموردين الذين عليهم ديون
  Future<List<SupplierModel>> getSuppliersWithDebt() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: 'is_active = 1 AND balance > 0',
      orderBy: 'balance DESC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ بحث
  Future<List<SupplierModel>> searchSuppliers(String query) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: '(name LIKE ? OR phone LIKE ? OR company_name LIKE ?) AND is_active = 1',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ جلب مورد بالمعرف
  Future<SupplierModel?> getSupplierById(int id) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (suppliers.isNotEmpty) {
      return SupplierModel.fromMap(suppliers.first);
    }
    return null;
  }

  // ✅ إضافة مورد جديد
  Future<int> addSupplier(SupplierModel supplier) async => _dbHelper.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    if(supplier.name.trim().isEmpty)throw ArgumentError('اسم المورد مطلوب');
    final opening=RetailRules.minor(supplier.openingBalance);
    final now=DateTime.now();
    final id=await tx.insert('suppliers',{
      ...supplier.toDatabaseMap(), 'uuid':supplier.uuid.isEmpty?_uuid.v4():supplier.uuid,
      'balance':opening/100,'opening_balance':opening/100,'total_paid':0,'total_debt':0,'total_purchases':0,
      'created_at':now.toIso8601String(),'updated_at':now.toIso8601String(),
    });
    await RetailRepository(_dbHelper).audit(tx,actor,'suppliers',id,'create','Supplier created; opening debt: $opening minor units (legacy opening, not a posted journal)');
    return id;
  });

  // The edit form provides only contact fields. Never write its default zero
  // financial fields over existing debt, payments, or opening balances.
  Future<int> updateSupplier(SupplierModel supplier) => _dbHelper.transaction((tx) => updateContact(tx,supplier));
  static Future<int> updateContact(Transaction tx,SupplierModel supplier) async {
    final actor=await StoreProvider.requireManager(tx);
    if(supplier.id==null||supplier.name.trim().isEmpty)throw ArgumentError('بيانات المورد غير صالحة');
    final n=await tx.update('suppliers',{
      'name':supplier.name.trim(),'phone':supplier.phone,'email':supplier.email,
      'address':supplier.address,'company_name':supplier.companyName,
      'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated',
    },where:'id=?',whereArgs:[supplier.id]);
    if(n!=1)throw StateError('المورد غير موجود');
    await RetailRepository().audit(tx,actor,'suppliers',supplier.id,'update','Supplier contact details updated; financial values preserved');
    return n;
  }

  Future<int> deactivateSupplier(int id) => _setActive(id,false);
  Future<int> activateSupplier(int id) => _setActive(id,true);
  Future<int> _setActive(int id,bool active) => _dbHelper.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    final n=await tx.update('suppliers',{'is_active':active?1:0,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[id]);
    if(n!=1)throw StateError('المورد غير موجود');
    await RetailRepository(_dbHelper).audit(tx,actor,'suppliers',id,active?'activate':'deactivate','Supplier status changed');
    return n;
  });

  // Legacy manual debt API, not called by current purchase receipt workflow.
  Future<int> addPurchaseDebt(int supplierId,double amount) async => _dbHelper.transaction((tx) async {
    final actor=await StoreProvider.requireManager(tx);
    final value=RetailRules.minor(amount);
    if(value<=0)throw ArgumentError('الدين غير صالح');
    final rows=await tx.query('suppliers',where:'id=?',whereArgs:[supplierId]);
    if(rows.isEmpty)return -1;
    final row=rows.single;
    final n=await tx.update('suppliers',{
      'balance':(RetailRules.minor(row['balance'] as num)+value)/100,
      'total_purchases':(RetailRules.minor(row['total_purchases'] as num)+value)/100,
      'total_debt':(RetailRules.minor(row['total_debt'] as num)+value)/100,
      'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated',
    },where:'id=?',whereArgs:[supplierId]);
    await RetailRepository(_dbHelper).audit(tx,actor,'suppliers',supplierId,'legacy_manual_debt','Legacy unposted debt: $value minor units');
    return n;
  });

  // ✅ إحصائيات الموردين
  Future<Map<String, dynamic>> getSuppliersStats() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final totalResult = await _dbHelper.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSuppliers} WHERE is_active = 1',
    );
    final debtResult = await _dbHelper.rawQuery(
      'SELECT COALESCE(SUM(balance), 0) as total FROM ${DatabaseConstants.tableSuppliers} WHERE is_active = 1 AND balance > 0',
    );
    final paidResult = await _dbHelper.rawQuery(
      'SELECT COALESCE(SUM(total_paid), 0) as total FROM ${DatabaseConstants.tableSuppliers}',
    );

    return {
      'total_suppliers': totalResult.first['count'] as int? ?? 0,
      'total_debt': (debtResult.first['total'] as num?)?.toDouble() ?? 0,
      'total_paid': (paidResult.first['total'] as num?)?.toDouble() ?? 0,
    };
  }
}