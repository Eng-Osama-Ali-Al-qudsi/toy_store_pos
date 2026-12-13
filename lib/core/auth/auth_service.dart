import 'login_throttle.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../../modules/manager/data/models/user_model.dart';
import 'password_hasher.dart';
import 'session_manager.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SessionManager _sessionManager = SessionManager.instance;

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

      if (!user.isActive) {
        return AuthResult.failure('هذا الحساب معطل، تواصل مع المدير');
      }

      if (!await PasswordHasher.verifyAsync(password, user.passwordHash)) {
        return AuthResult.failure('كلمة المرور غير صحيحة');
      }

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

      final authenticated = upgraded==null?user:user.copyWith(passwordHash:upgraded);
      await LoginThrottle.success(username);
      await _sessionManager.saveSession(authenticated);

      return AuthResult.success(authenticated);
    } catch (e) {
      return AuthResult.failure('فشل تسجيل الدخول: $e');
    }
  }

  Future<void> logout() async {
    await _sessionManager.endSession();
  }

  Future<UserModel?> getCurrentUser() async {
    return await _sessionManager.getCurrentUser();
  }

  Future<bool> hasManager() async {
    final users = await _dbHelper.query(
      DatabaseConstants.tableUsers,
      where: 'role = ?',
      whereArgs: ['manager'],
    );
    return users.isNotEmpty;
  }

  Future<AuthResult> createFirstManager({
    required String username,
    required String password,
    required String fullName,
    String? phone,
    String? email,
  }) async {
    try {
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

      final result = await _dbHelper.insert(
        DatabaseConstants.tableUsers,
        user.toDatabaseMap(),
      );

      if (result > 0) {
        return AuthResult.success(user);
      }
      return AuthResult.failure('فشل إنشاء حساب المدير');
    } catch (e) {
      return AuthResult.failure('فشل إنشاء حساب المدير: $e');
    }
  }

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