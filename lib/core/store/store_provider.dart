import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../auth/session_manager.dart';
import '../database/database_helper.dart';
import 'business_preset.dart';
import 'store_profile.dart';

class StoreProvider extends ChangeNotifier {
  StoreProfile _profile = const StoreProfile();
  StoreProfile get profile => _profile;
  // For legacy localization getters and non-widget PDF code.
  static StoreProfile current = const StoreProfile();

  Future<void> reload() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('store_settings');
    _profile = StoreProfile.fromSettings({for (final row in rows) row['key'] as String: row['value'] as String? ?? ''});
    current = _profile;
    notifyListeners();
  }

  static Future<int> requireManager(DatabaseExecutor db) async {
    final uuid = await SessionManager.instance.getSessionToken();
    if (uuid == null || uuid.isEmpty) throw StateError('يلزم تسجيل الدخول كمدير');
    final rows = await db.query('users', where: 'uuid = ? AND role = ? AND is_active = 1',
      whereArgs: [uuid, 'manager']);
    if (rows.isEmpty) throw StateError('غير مصرح بتعديل إعدادات المتجر');
    return rows.first['id'] as int;
  }

  static Future<void> writeProfile(DatabaseExecutor db, StoreProfile profile, {bool suggestCategories = false}) async {
    final error = profile.validate();
    if (error != null) throw ArgumentError(error);
    for (final entry in profile.toSettings().entries) {
      final n = await db.update('store_settings', {'value': entry.value, 'updated_at': DateTime.now().toIso8601String()}, where: 'key = ?', whereArgs: [entry.key]);
      if (n == 0) await db.insert('store_settings', {'key': entry.key, 'value': entry.value});
    }
    final businessName = profile.businessType == 'custom' ? profile.customType.trim() : (profile.businessType == 'grocery' ? 'بقالة' : BusinessPreset.byId(profile.businessType).label);
    await db.insert('retail_businesses', {'name':businessName}, conflictAlgorithm:ConflictAlgorithm.ignore);
    final businessRows=await db.query('retail_businesses',where:'name=? COLLATE NOCASE',whereArgs:[businessName]);
    final businessId='${businessRows.single['id']}';
    final changed=await db.update('store_settings',{'value':businessId},where:'key=?',whereArgs:['retail_business_id']);
    if(changed==0)await db.insert('store_settings',{'key':'retail_business_id','value':businessId});
    if (suggestCategories) {
      for (final name in BusinessPreset.byId(profile.businessType).categories) {
        await db.insert('categories', {'uuid': const Uuid().v4(), 'name': name}, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
  }

  Future<void> save(StoreProfile profile, {bool suggestCategories = false}) async {
    await DatabaseHelper.instance.transaction((txn) async {
      final userId = await requireManager(txn);
      await writeProfile(txn, profile, suggestCategories: suggestCategories);
      await txn.insert('audit_logs', {'uuid': const Uuid().v4(), 'user_id': userId,
        'action': 'update', 'entity_type': 'store_settings', 'description': 'Store profile updated'});
    });
    _profile = profile;
    current = profile;
    notifyListeners();
  }

  /// Display-only preferences must not overwrite business identity or financial settings.
  static Future<void> writeDisplayPreferences(DatabaseExecutor tx, StoreProfile profile) async {
    final actor = await requireManager(tx);
    if(!StoreProfile.periodDays.contains(profile.defaultPeriod))throw ArgumentError('فترة غير صالحة');
    final settings=profile.toSettings();
    for(final key in ['manager_menu_order','manager_hidden_menu','dashboard_order','dashboard_hidden','dashboard_shortcuts','dashboard_shortcuts_hidden','dashboard_trend','dashboard_period']) {
      final value=settings[key]!;
      final n=await tx.update('store_settings',{'value':value,'updated_at':DateTime.now().toIso8601String()},where:'key=?',whereArgs:[key]);
      if(n==0)await tx.insert('store_settings',{'key':key,'value':value});
    }
    await tx.insert('audit_logs',{'uuid':const Uuid().v4(),'user_id':actor,'action':'update','entity_type':'store_settings','description':'Display preferences updated'});
  }

  Future<void> saveDisplayPreferences(StoreProfile profile) async {
    await DatabaseHelper.instance.transaction((tx)=>writeDisplayPreferences(tx,profile));
    await reload();
  }

  Future<void> addCategory(String name) async {
    name = name.trim();
    if (name.isEmpty || name.length > 100) throw ArgumentError('اسم التصنيف غير صالح');
    await DatabaseHelper.instance.transaction((txn) async {
      await requireManager(txn);
      await txn.insert('categories', {'uuid': const Uuid().v4(), 'name': name});
    });
  }
  Future<void> updateCategory(int id, String name, bool active) async {
    name = name.trim();
    if (name.isEmpty || name.length > 100) throw ArgumentError('اسم التصنيف غير صالح');
    await DatabaseHelper.instance.transaction((txn) async {
      await requireManager(txn);
      if (!active) {
        final products = await txn.query('products', where: 'category_id = ? AND is_active = 1', whereArgs: [id], limit: 1);
        if (products.isNotEmpty) throw StateError('انقل المنتجات النشطة إلى تصنيف آخر أولًا');
      }
      await txn.update('categories', {'name': name, 'is_active': active ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
    });
  }

}
