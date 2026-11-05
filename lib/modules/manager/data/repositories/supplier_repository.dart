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
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      orderBy: 'name ASC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ الموردين النشطين فقط
  Future<List<SupplierModel>> getActiveSuppliers() async {
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: 'is_active = 1',
      orderBy: 'name ASC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ الموردين الذين عليهم ديون
  Future<List<SupplierModel>> getSuppliersWithDebt() async {
    final suppliers = await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: 'is_active = 1 AND balance > 0',
      orderBy: 'balance DESC',
    );
    return suppliers.map((s) => SupplierModel.fromMap(s)).toList();
  }

  // ✅ بحث
  Future<List<SupplierModel>> searchSuppliers(String query) async {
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
  Future<int> addSupplier(SupplierModel supplier) async {
    final supplierWithUuid = supplier.copyWith(
      uuid: supplier.uuid.isEmpty ? _uuid.v4() : supplier.uuid,
      balance: supplier.openingBalance, // الرصيد الابتدائي
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return await _dbHelper.insert(
      DatabaseConstants.tableSuppliers,
      supplierWithUuid.toDatabaseMap(),
    );
  }

  // ✅ تحديث بيانات مورد
  Future<int> updateSupplier(SupplierModel supplier) async {
    final updated = supplier.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: 'updated',
    );
    return await _dbHelper.update(
      DatabaseConstants.tableSuppliers,
      updated.toDatabaseMap(),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
  }

  // ✅ تعطيل مورد (لا نحذف)
  Future<int> deactivateSupplier(int id) async {
    return await _dbHelper.update(
      DatabaseConstants.tableSuppliers,
      {
        'is_active': 0,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ✅ تفعيل مورد
  Future<int> activateSupplier(int id) async {
    return await _dbHelper.update(
      DatabaseConstants.tableSuppliers,
      {
        'is_active': 1,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ✅ زيادة الدين عند شراء جديد
  Future<int> addPurchaseDebt(int supplierId, double amount) async {
    final supplier = await getSupplierById(supplierId);
    if (supplier == null) return -1;

    return await _dbHelper.update(
      DatabaseConstants.tableSuppliers,
      {
        'balance': supplier.balance + amount,
        'total_purchases': supplier.totalPurchases + amount,
        'total_debt': supplier.totalDebt + amount,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [supplierId],
    );
  }

  // ✅ إحصائيات الموردين
  Future<Map<String, dynamic>> getSuppliersStats() async {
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