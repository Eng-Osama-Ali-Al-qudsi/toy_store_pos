import '../../../../features/retail/data/retail_repository.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../core/rbac/permission.dart';
import 'package:uuid/uuid.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  CustomerRepository(this._dbHelper);

  Future<List<CustomerModel>> getAllCustomers() async {
    await RetailRepository.require(await _dbHelper.database, Permission.viewCustomers);
    final customers = await _dbHelper.query(
      DatabaseConstants.tableCustomers,
      where: 'is_active = 1',
      orderBy: 'full_name ASC',
    );
    return customers.map((customer) => CustomerModel.fromMap(customer)).toList();
  }

  Future<List<CustomerModel>> searchCustomers(String query) async {
    await RetailRepository.require(await _dbHelper.database, Permission.viewCustomers);
    final customers = await _dbHelper.query(
      DatabaseConstants.tableCustomers,
      where: '(full_name LIKE ? OR phone LIKE ?) AND is_active = 1',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'full_name ASC',
    );
    return customers.map((customer) => CustomerModel.fromMap(customer)).toList();
  }

  Future<CustomerModel?> getCustomerById(int id) async {
    await RetailRepository.require(await _dbHelper.database, Permission.viewCustomers);
    final customers = await _dbHelper.query(
      DatabaseConstants.tableCustomers,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (customers.isNotEmpty) {
      return CustomerModel.fromMap(customers.first);
    }
    return null;
  }

  Future<CustomerModel?> getCustomerByPhone(String phone) async {
    await RetailRepository.require(await _dbHelper.database, Permission.viewCustomers);
    final customers = await _dbHelper.query(
      DatabaseConstants.tableCustomers,
      where: 'phone = ? AND is_active = 1',
      whereArgs: [phone],
    );
    if (customers.isNotEmpty) {
      return CustomerModel.fromMap(customers.first);
    }
    return null;
  }

  Future<int> addCustomer(CustomerModel customer) async {
    if(customer.totalDebt!=0||customer.totalPurchases!=0||customer.fullName.trim().isEmpty)throw ArgumentError('اسم العميل مطلوب؛ الأرصدة تُنشأ من العمليات المالية فقط');
    return _dbHelper.transaction((tx)async{
      final actor=await StoreProvider.requireManager(tx);
      final customerWithUuid = customer.copyWith(uuid: customer.uuid.isEmpty ? _uuid.v4() : customer.uuid, createdAt: DateTime.now(), updatedAt: DateTime.now());
      final id=await tx.insert(DatabaseConstants.tableCustomers,customerWithUuid.toDatabaseMap());
      await RetailRepository().audit(tx,actor,'customers',id,'create','Customer created');
      return id;
    });
  }

  Future<int> updateCustomer(CustomerModel customer) async {
    return _dbHelper.transaction((tx) async {
      final actor=await StoreProvider.requireManager(tx);
      if(customer.fullName.trim().isEmpty)throw ArgumentError('اسم العميل مطلوب');
      if(!customer.isActive)await _canDeactivate(tx,customer.id!);
      final map = customer.toDatabaseMap()
        ..remove('total_purchases')
        ..remove('total_debt')
        ..remove('uuid')
        ..remove('created_at');
      map['updated_at'] = DateTime.now().toIso8601String();
      map['sync_status'] = 'updated';
      final n=await tx.update(DatabaseConstants.tableCustomers, map, where:'id=?', whereArgs:[customer.id]);
      if(n>0)await RetailRepository().audit(tx,actor,'customers',customer.id!,'update','Customer contact updated');
      return n;
    });
  }

  static Future<void> _canDeactivate(DatabaseExecutor tx,int id)async{
    final customer=await tx.query('customers',where:'id=?',whereArgs:[id]);
    if(customer.isEmpty)throw StateError('عميل غير موجود');
    if((customer.single['total_debt'] as num? ?? 0)!=0||(await tx.query('customer_debts',where:'customer_id=? AND remaining_amount<>0',whereArgs:[id],limit:1)).isNotEmpty){throw StateError('لا يمكن إيقاف عميل عليه مديونية غير مسوّاة');}
  }
  Future<int> deactivateCustomer(int id) => _dbHelper.transaction((tx)=>postDeactivate(tx,id));
  static Future<int> postDeactivate(DatabaseExecutor tx,int id)async{
    final actor=await StoreProvider.requireManager(tx);
    await _canDeactivate(tx,id);
    final n=await tx.update(DatabaseConstants.tableCustomers,{'is_active':0,'updated_at':DateTime.now().toIso8601String(),'sync_status':'updated'},where:'id=?',whereArgs:[id]);
    if(n>0)await RetailRepository().audit(tx,actor,'customers',id,'update','Customer deactivated');
    return n;
  }
}
