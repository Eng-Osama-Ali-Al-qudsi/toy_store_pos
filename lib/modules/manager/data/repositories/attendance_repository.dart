import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../../features/retail/data/retail_repository.dart';
import '../../../../core/rbac/permission.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final DatabaseHelper _dbHelper;
  AttendanceRepository(this._dbHelper);

  static String day(DateTime now) => '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';

  Future<int> checkIn(int userId) => _dbHelper.transaction((tx) => postCheckIn(tx, userId, DateTime.now()));
  /// Same transaction for the UI and acceptance tests; only one open session per user.
  static Future<int> postCheckIn(DatabaseExecutor tx, int userId, DateTime now) async {
    final actor = await RetailRepository.require(tx, Permission.checkIn);
    if (actor != userId) throw StateError('لا يمكن تسجيل حضور مستخدم آخر');
    final existing = await tx.query('attendance', where: 'user_id=? AND check_out_time IS NULL', whereArgs: [userId]);
    if (existing.isNotEmpty) return -2;
    final id = await tx.insert('attendance', AttendanceModel(uuid: const Uuid().v4(), userId: userId, date: day(now), checkInTime: now).toDatabaseMap());
    await RetailRepository().audit(tx, actor, 'attendance', id, 'check_in', 'Attendance recorded');
    return id;
  }
  Future<int> checkOut(int attendanceId) => _dbHelper.transaction((tx) => postCheckOut(tx, attendanceId, DateTime.now()));
  static Future<int> postCheckOut(DatabaseExecutor tx, int attendanceId, DateTime now) async {
    final actor = await RetailRepository.require(tx, Permission.checkOut);
    final rows = await tx.query('attendance', where: 'id=? AND user_id=? AND check_out_time IS NULL', whereArgs: [attendanceId, actor]);
    if (rows.isEmpty) return -1;
    final start = DateTime.parse(rows.single['check_in_time'] as String);
    final minutes = now.difference(start).inMinutes;
    if (now.isBefore(start)) throw StateError('وقت الجهاز غير صالح');
    // Long unclosed sessions after a crash need review instead of silently counting days of work.
    if (now.difference(start) > const Duration(hours: 24)) throw StateError('جلسة مفتوحة لأكثر من 24 ساعة؛ يلزم مراجعة المدير');
    final count = await tx.update('attendance', {'check_out_time': now.toIso8601String(), 'work_hours': minutes / 60.0, 'sync_status': 'updated'}, where: 'id=? AND check_out_time IS NULL', whereArgs: [attendanceId]);
    await RetailRepository().audit(tx, actor, 'attendance', attendanceId, 'check_out', 'Attendance closed');
    return count;
  }
  static Future<bool> automatic(DatabaseExecutor tx) async {
    final rows=await tx.query('store_settings',columns:['value'],where:"key='attendance_policy'");
    return rows.isNotEmpty&&rows.single['value']=='login_logout';
  }
  Future<bool> automaticPolicy() async {final db=await _dbHelper.database;await StoreProvider.requireManager(db);return automatic(db);}
  Future<void> setAutomatic(bool enabled)=>_dbHelper.transaction((tx)async{
    final actor=await StoreProvider.requireManager(tx);
    await tx.insert('store_settings',{'key':'attendance_policy','value':enabled?'login_logout':'manual'},conflictAlgorithm:ConflictAlgorithm.replace);
    await RetailRepository().audit(tx,actor,'store_settings',null,'update','Attendance policy: ${enabled?'login_logout':'manual'}');
  });
  /// Explicit manager-confirmed correction only; no guessed crash/logout time.
  Future<void> resolveOpen(int id,DateTime end,String reason)=>_dbHelper.transaction((tx)=>postResolution(tx,id,end,reason));
  static Future<void> postResolution(DatabaseExecutor tx,int id,DateTime end,String reason) async {
    final actor=await StoreProvider.requireManager(tx);
    if(reason.trim().isEmpty||end.isAfter(DateTime.now()))throw ArgumentError('سبب المراجعة ووقت الانتهاء الفعلي مطلوبان');
    final row=(await tx.query('attendance',where:'id=? AND check_out_time IS NULL',whereArgs:[id])).single;
    final start=DateTime.parse(row['check_in_time'] as String);
    if(end.isBefore(start))throw ArgumentError('وقت الانتهاء قبل البداية');
    final minutes=end.difference(start).inMinutes;
    if(minutes>1440)throw ArgumentError('حدد وقت عمل فعلي لا يتجاوز 24 ساعة');
    await tx.update('attendance',{'check_out_time':end.toIso8601String(),'work_hours':minutes/60.0,'notes':reason.trim(),'sync_status':'updated'},where:'id=? AND check_out_time IS NULL',whereArgs:[id]);
    await RetailRepository().audit(tx,actor,'attendance',id,'resolve','Confirmed end ${end.toIso8601String()}: ${reason.trim()}');
  }
  static Future<void> requireReader(DatabaseExecutor tx, int userId) async {
    final actor = await RetailRepository.require(tx, Permission.viewAttendance);
    if (actor != userId) await StoreProvider.requireManager(tx);
  }
  Future<AttendanceModel?> getTodayAttendance(int userId) async {
    final db = await _dbHelper.database;
    await requireReader(db, userId);
    final records = await db.query(DatabaseConstants.tableAttendance,
      where: 'user_id=? AND (date=? OR check_out_time IS NULL)', whereArgs: [userId, day(DateTime.now())],
      orderBy: 'CASE WHEN check_out_time IS NULL THEN 0 ELSE 1 END, check_in_time DESC', limit: 1);
    return records.isEmpty ? null : AttendanceModel.fromMap(records.first);
  }
  Future<List<AttendanceModel>> getAttendanceByUser(int userId) async {
    final db = await _dbHelper.database;
    await requireReader(db, userId);
    final records = await db.query(DatabaseConstants.tableAttendance, where: 'user_id=?', whereArgs: [userId], orderBy: 'date DESC, check_in_time DESC');
    return records.map(AttendanceModel.fromMap).toList();
  }
  Future<List<AttendanceModel>> getAllAttendance() async {
    final db = await _dbHelper.database;
    await StoreProvider.requireManager(db);
    final records = await db.query(DatabaseConstants.tableAttendance, orderBy: 'date DESC, check_in_time DESC');
    return records.map(AttendanceModel.fromMap).toList();
  }
}
