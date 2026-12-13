import '../../../../core/store/store_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  UserRepository(this._dbHelper);

  Future<List<UserModel>> getAllUsers() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      orderBy: 'created_at DESC',
    );
    return users.map((user) => UserModel.fromMap(user)).toList();
  }

  Future<List<UserModel>> getWorkers() async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      where: 'role = ? AND is_active = 1',
      whereArgs: ['worker'],
      orderBy: 'full_name ASC',
    );
    return users.map((user) => UserModel.fromMap(user)).toList();
  }

  Future<UserModel?> getUserById(int id) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (users.isNotEmpty) {
      return UserModel.fromMap(users.first);
    }
    return null;
  }

  Future<UserModel?> getUserByUsername(String username) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      where: 'username = ?',
      whereArgs: [username],
    );
    if (users.isNotEmpty) {
      return UserModel.fromMap(users.first);
    }
    return null;
  }

  Future<int> addUser(UserModel user) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final userWithUuid = user.copyWith(
      uuid: user.uuid.isEmpty ? _uuid.v4() : user.uuid,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return await _dbHelper.insert(
      DatabaseConstants.tableUsers,
      userWithUuid.toDatabaseMap(),
    );
  }

  Future<int> updateUser(UserModel user) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final updatedUser = user.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: 'updated',
    );
    return await _dbHelper.update(
      DatabaseConstants.tableUsers,
      updatedUser.toDatabaseMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deactivateUser(int id) async {
    final actor=await StoreProvider.requireManager(await _dbHelper.database);
    if(actor==id)throw StateError('لا يمكن تعطيل حسابك الحالي');
    return await _dbHelper.update(
      DatabaseConstants.tableUsers,
      {
        'is_active': 0,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> activateUser(int id) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.update(
      DatabaseConstants.tableUsers,
      {
        'is_active': 1,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> resetPassword(int id, String newPasswordHash) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.update(
      DatabaseConstants.tableUsers,
      {
        'password_hash': newPasswordHash,
        'must_change_password': 1,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static const activitySql = """
SELECT u.id,u.full_name,u.username,u.role,u.is_active,u.last_login_at,
 (SELECT COUNT(*) FROM sales s WHERE s.sold_by=u.id AND s.status='completed') AS invoices,
 COALESCE((SELECT SUM(s.total_amount-COALESCE((SELECT SUM(f.amount_minor)/100.0 FROM returns r JOIN retail_refunds f ON f.return_id=r.id WHERE r.sale_id=s.id),0)) FROM sales s WHERE s.sold_by=u.id AND s.status='completed'),0) AS sales,
 COALESCE((SELECT SUM(work_hours) FROM attendance a WHERE a.user_id=u.id AND a.check_out_time IS NOT NULL),0) AS hours
FROM users u ORDER BY u.full_name
""";
  static Future<List<Map<String,Object?>>> activity(DatabaseExecutor tx) async {
    await StoreProvider.requireManager(tx);
    return tx.rawQuery(activitySql);
  }
  Future<List<Map<String,Object?>>> activitySummary() async => activity(await _dbHelper.database);
  Future<List<Map<String,Object?>>> sessions(int id) async {
    final db=await _dbHelper.database;
    await StoreProvider.requireManager(db);
    return db.query('audit_logs',columns:['action','created_at','device_info','description'],where:"user_id=? AND entity_type='user_session'",whereArgs:[id],orderBy:'id DESC',limit:100);
  }
  Future<bool> isUsernameExists(String username) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      where: 'username = ?',
      whereArgs: [username],
    );
    return users.isNotEmpty;
  }
}