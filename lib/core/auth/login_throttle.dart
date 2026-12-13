import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../database/database_helper.dart';

/// Local persisted attempt budget. Applies to both existing login services.
/// This is not protection against an attacker who can modify the SQLite file.
class LoginThrottle {
  static const maximum=5;
  static const window=Duration(minutes:5);
  static String _key(String username)=>'security_login_${sha256.convert(utf8.encode(username.trim().toLowerCase()))}';
  static Future<void> reserve(String username)async=>DatabaseHelper.instance.transaction((tx)async{
    final key=_key(username);final now=DateTime.now().millisecondsSinceEpoch;
    final rows=await tx.query('store_settings',where:'key=?',whereArgs:[key]);
    var start=now,count=0;
    if(rows.isNotEmpty){final value=jsonDecode(rows.single['value'] as String) as Map<String,dynamic>;final saved=value['start'] as int;final attempts=value['count'] as int;if(now>=saved&&now-saved<window.inMilliseconds){start=saved;count=attempts;}}
    if(count>=maximum)throw StateError('محاولات دخول كثيرة. أعد المحاولة بعد خمس دقائق.');
    final encoded=jsonEncode({'start':start,'count':count+1});
    if(rows.isEmpty){await tx.insert('store_settings',{'key':key,'value':encoded});}else{await tx.update('store_settings',{'value':encoded},where:'key=?',whereArgs:[key]);}
  });
  static Future<void> success(String username)async=>DatabaseHelper.instance.transaction((tx)async{await tx.delete('store_settings',where:'key=?',whereArgs:[_key(username)]);});
}
