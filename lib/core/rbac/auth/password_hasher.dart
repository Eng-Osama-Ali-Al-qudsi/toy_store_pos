import '../../auth/password_hasher.dart' as shared;
class PasswordHasher {
  PasswordHasher._();
  static String hash(String password)=>shared.PasswordHasher.hashPassword(password);
  static bool verify(String password,String hash)=>shared.PasswordHasher.verifyPassword(password,hash);
  static bool needsUpgrade(String hash)=>shared.PasswordHasher.needsUpgrade(hash);
  static Future<String> hashAsync(String password)=>shared.PasswordHasher.hashAsync(password);
  static Future<bool> verifyAsync(String password,String hash)=>shared.PasswordHasher.verifyAsync(password,hash);
}
