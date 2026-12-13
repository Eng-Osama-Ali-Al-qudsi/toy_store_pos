import '../database/database_helper.dart';
import '../../modules/manager/data/repositories/attendance_repository.dart';
import '../../features/retail/data/retail_repository.dart';
import '../rbac/permission.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../modules/manager/data/models/user_model.dart';

class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _sessionKey = 'session_token';
  static const String _userKey = 'current_user';
  static const String _roleKey = 'current_role';
  static const String _auditSessionKey = 'retail_audit_session';
  static const String _expiresKey = 'session_expires_at';
  static const Duration lifetime=Duration(hours:24);
  int? _autoAttendanceId;

  Future<void> saveSession(UserModel user) async {
    await endSession();
    final session = const Uuid().v4();
    try {
    await _storage.write(key:_auditSessionKey,value:jsonEncode({'actor':user.id,'account':user.uuid,'session':session}));
    await _storage.write(key:_expiresKey,value:DateTime.now().add(lifetime).millisecondsSinceEpoch.toString());
    await _storage.write(key: _sessionKey, value: user.uuid);
    await _storage.write(key: _roleKey, value: user.role);
    await _storage.write(key: _userKey, value: jsonEncode({'id': user.id, 'uuid': user.uuid}));
      await DatabaseHelper.instance.insert('audit_logs', {'uuid':const Uuid().v4(),'user_id':user.id,'action':'login','entity_type':'user_session','entity_id':user.id,'device_info':'session:$session','description':'Authenticated ${user.role}'});
    } catch (_) { await clearSession(); rethrow; }
    _autoAttendanceId=await _attendance(user, start:true);
  }

  Future<int?> _attendance(UserModel user,{required bool start}) async {
    if(!user.isWorker||user.id==null)return null;
    try {
      return await DatabaseHelper.instance.transaction<int?>((tx)async{
        if(!await AttendanceRepository.automatic(tx))return null;
        if(!await RetailRepository.allowed(tx,start?Permission.checkIn:Permission.checkOut))return null;
        final open=await tx.query('attendance',where:'user_id=? AND check_out_time IS NULL',whereArgs:[user.id]);
        if(start&&open.isEmpty){
          final id=await AttendanceRepository.postCheckIn(tx,user.id!,DateTime.now());
          return id>0?id:null;
        }else if(!start&&open.length==1&&open.single['id']==_autoAttendanceId){
          await AttendanceRepository.postCheckOut(tx,open.single['id'] as int,DateTime.now());
        }
        return null;
      });
    }catch(_){
      // Authentication is independent; unresolved work sessions remain for manager review.
      return null;
    }
  }

  Future<String?> auditSessionId(int actor) async {
    final raw=await _storage.read(key:_auditSessionKey);
    if(raw==null)return null;
    try {
      final value=jsonDecode(raw) as Map<String,dynamic>;
      if(value['actor']!=actor || value['account']!=await _storage.read(key:_sessionKey))return null;
      return value['session'] as String?;
    } catch (_) { return null; }
  }

  /// Explicit sign-out only. Expiration never opens a nested database transaction.
  Future<void> endSession() async {
    try {
      final user=await getCurrentUser();
      if(user!=null && user.id!=null){
        await _attendance(user,start:false);
        final session=await auditSessionId(user.id!);
        if(session!=null)await DatabaseHelper.instance.insert('audit_logs', {'uuid':const Uuid().v4(),'user_id':user.id,'action':'logout','entity_type':'user_session','entity_id':user.id,'device_info':'session:$session','description':'Explicit sign-out'});
      }
    } catch (_) {
      // A failed audit write must not keep an authenticated session alive.
    } finally { await clearSession(); }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final token=await getSessionToken();if(token==null)return null;
      final userJson = await _storage.read(key: _userKey);
      if (userJson != null && userJson.isNotEmpty) {
        final saved = jsonDecode(userJson) as Map<String, dynamic>;
        if(saved['uuid']!=token)return null;
        final rows = await DatabaseHelper.instance.query('users', where: 'uuid = ? AND is_active = 1', whereArgs: [saved['uuid']]);
        if (rows.isEmpty) return null;
        final user = UserModel.fromMap(rows.first);
        if (saved.containsKey('password_hash')) await _storage.write(key: _userKey, value: jsonEncode({'id': user.id, 'uuid': user.uuid}));
        return user;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<String?> getSessionToken() async {
    final token=await _storage.read(key:_sessionKey);if(token==null||token.isEmpty)return null;
    final now=DateTime.now().millisecondsSinceEpoch;final value=await _storage.read(key:_expiresKey);
    // Upgrade legacy secure sessions once, without invalidating the original account.
    if(value==null){await _storage.write(key:_expiresKey,value:(now+lifetime.inMilliseconds).toString());return token;}
    final expiry=int.tryParse(value);if(expiry==null||now>=expiry){await clearSession();return null;}
    return token;
  }

  Future<String?> getCurrentRole() async {
    return (await getCurrentUser())?.role;
  }

  Future<bool> isLoggedIn() async {
    final token = await getSessionToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async {
    _autoAttendanceId=null;
    await _storage.delete(key: _auditSessionKey);
    await _storage.delete(key: _expiresKey);
    await _storage.delete(key: _sessionKey);
    await _storage.delete(key: _userKey);
    await _storage.delete(key: _roleKey);
  }
}