import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../store/initial_store_options.dart';
import '../../auth/login_throttle.dart';
import '../../store/store_profile.dart';
import '../../store/store_provider.dart';
import 'package:toy_store_pos/core/database/database_helper.dart';
import 'package:toy_store_pos/core/database/database_constants.dart';
import 'package:toy_store_pos/modules/manager/data/models/user_model.dart';
import 'password_hasher.dart';
import 'session_manager.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SessionManager _sessionManager = SessionManager.instance;

  // تسجيل الدخول
  Future<AuthResult> login(String username, String password, {String? expectedRole}) async {
    try {
      await LoginThrottle.reserve(username);
      final users = await _dbHelper.query(
        DatabaseConstants.tableUsers,
        where: 'username = ?',
        whereArgs: [username],
      );

      if (users.isEmpty) {
        return AuthResult.failure('اسم المستخدم غير موجود');
      }

      final user = UserModel.fromMap(users.first);
      if (expectedRole != null && user.role != expectedRole) return AuthResult.failure('نوع الحساب غير مطابق للدخول المحدد');

      // التحقق من حالة الحساب
      if (!user.isActive) {
        return AuthResult.failure('هذا الحساب معطل، تواصل مع المدير');
      }

      // التحقق من كلمة المرور
      if (!await PasswordHasher.verifyAsync(password, user.passwordHash)) {
        return AuthResult.failure('كلمة المرور غير صحيحة');
      }

      // تحديث آخر تسجيل دخول
      final upgraded = PasswordHasher.needsUpgrade(user.passwordHash) ? await PasswordHasher.hashAsync(password) : null;
      await _dbHelper.update(
        DatabaseConstants.tableUsers,
        {
          if(upgraded!=null)'password_hash':upgraded,
          'last_login_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [user.id],
      );

      // حفظ الجلسة
      final authenticated = upgraded==null?user:user.copyWith(passwordHash:upgraded);
      await LoginThrottle.success(username);
      await _sessionManager.saveSession(authenticated);

      return AuthResult.success(authenticated);
    } catch (e) {
      return AuthResult.failure('فشل تسجيل الدخول: $e');
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _sessionManager.endSession();
  }

  // التحقق من الجلسة الحالية
  Future<UserModel?> getCurrentUser() async {
    return await _sessionManager.getCurrentUser();
  }

  // التحقق من وجود مدير مسجل
  Future<bool> hasManager() async {
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      where: 'role = ?',
      whereArgs: ['manager'],
    );
    return users.isNotEmpty;
  }

  // إنشاء مدير أول مرة
  Future<AuthResult> createFirstManager({
    required String username,
    required String password,
    required String fullName,
    String? phone,
    String? email,
    StoreProfile? storeProfile,
    InitialStoreOptions initialOptions = const InitialStoreOptions(),
  }) async {
    try {
      if (username.trim().isEmpty || fullName.trim().isEmpty || password.length < 8) {
        return AuthResult.failure('أدخل بيانات المدير وكلمة مرور من 8 أحرف على الأقل');
      }
      initialOptions.validate();
      // التحقق من عدم وجود مدير سابق
      if (await hasManager()) {
        return AuthResult.failure('يوجد مدير مسجل مسبقاً');
      }

      final user = UserModel(
        uuid: 'manager-${DateTime.now().millisecondsSinceEpoch}',
        username: username,
        passwordHash: await PasswordHasher.hashAsync(password),
        fullName: fullName,
        phone: phone,
        email: email,
        role: 'manager',
        isActive: true,
        mustChangePassword: false,
      );

      final result = await _dbHelper.transaction((txn) => postFirstManager(txn, user, storeProfile, initialOptions));

      if (result > 0) {
        return AuthResult.success(user);
      }
      return AuthResult.failure('فشل إنشاء حساب المدير');
    } catch (e) {
      return AuthResult.failure('فشل إنشاء حساب المدير: $e');
    }
  }

  /// Single bootstrap transaction; an existing manager cannot be replaced.
  static Future<int> postFirstManager(DatabaseExecutor txn, UserModel user, StoreProfile? profile, InitialStoreOptions options) async {
    if (!user.isManager || !user.isActive || user.username.trim().isEmpty || user.fullName.trim().isEmpty || user.passwordHash.isEmpty) {
      throw ArgumentError('Invalid first manager');
    }
    final existing = await txn.query('users', where: "role = 'manager'", limit: 1);
    if (existing.isNotEmpty) throw StateError('يوجد مدير مسجل مسبقاً');
    options.validate();
    final id = await txn.insert(DatabaseConstants.tableUsers, user.toDatabaseMap());
    if (profile != null) await StoreProvider.writeProfile(txn, profile, suggestCategories: true);
    await _writeInitialOptions(txn, id, options);
    return id;
  }

  static Future<void> _writeInitialOptions(DatabaseExecutor tx, int actor, InitialStoreOptions options) async {
    options.validate();
    if (options.unitName.trim().isNotEmpty) {
      final rows = await tx.query('retail_units', where: 'name=? COLLATE NOCASE', whereArgs: [options.unitName.trim()]);
      if (rows.isEmpty) {
        await tx.insert('retail_units', {'name': options.unitName.trim(), 'dimension': options.dimension});
      } else if (rows.single['dimension'] != options.dimension) {
        throw StateError('الوحدة موجودة بنوع مختلف');
      }
    }
    if (options.walletName.trim().isNotEmpty) {
      final rows = await tx.query('wallets', where: 'name=? COLLATE NOCASE', whereArgs: [options.walletName.trim()]);
      if (rows.isNotEmpty) {
        throw StateError('اسم المحفظة موجود مسبقاً');
      }
      await tx.insert('wallets', {'uuid': const Uuid().v4(), 'name': options.walletName.trim(), 'initial_balance': 0, 'current_balance': 0, 'created_by': actor});
    }
    if (options.unitName.trim().isNotEmpty || options.walletName.trim().isNotEmpty) {
      await tx.insert('audit_logs', {'uuid': const Uuid().v4(), 'user_id': actor, 'action': 'create', 'entity_type': 'store_settings', 'description': 'Initial unit and zero-balance wallet setup'});
    }
  }

  // تغيير كلمة المرور
  Future<bool> changePassword(int userId, String newPassword) async {
    try {
      final current=await _sessionManager.getCurrentUser();
      if(current==null || current.id!=userId || newPassword.length<6)return false;
      final result = await _dbHelper.update(
        DatabaseConstants.tableUsers,
        {
          'password_hash': await PasswordHasher.hashAsync(newPassword),
          'must_change_password': 0,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }
}

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? message;

  AuthResult._({required this.success, this.user, this.message});

  factory AuthResult.success(UserModel user) {
    return AuthResult._(success: true, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(success: false, message: message);
  }
}