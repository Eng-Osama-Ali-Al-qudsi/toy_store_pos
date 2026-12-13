import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

/// Fixed V7 envelope: magic (4), random salt (16), nonce (12), tag (16), ciphertext.
/// No key or password is stored. The magic is authenticated as associated data.
class BackupCipher {
  static const magic=<int>[85,82,80,55]; // URP7
  static const headerSize=48;
  static const iterations=600000;
  static final _random=Random.secure();
  static bool isEncrypted(List<int> data)=>data.length>=4&&List.generate(4,(i)=>data[i]==magic[i]).every((v)=>v);
  static Future<SecretKey> _key(String password,List<int> salt) async {
    if(password.length<12||password.length>256)throw ArgumentError('كلمة مرور النسخة يجب أن تكون بين 12 و256 حرفًا');
    return Pbkdf2(macAlgorithm:Hmac.sha256(),iterations:iterations,bits:256).deriveKey(secretKey:SecretKey(utf8.encode(password)),nonce:salt);
  }
  static Future<Uint8List> encrypt(List<int> bytes,String password)async{
    final salt=List<int>.generate(16,(_)=>_random.nextInt(256));
    final nonce=List<int>.generate(12,(_)=>_random.nextInt(256));
    final key=await _key(password,salt);
    final box=await AesGcm.with256bits().encrypt(bytes,secretKey:key,nonce:nonce,aad:magic);
    return Uint8List.fromList([...magic,...salt,...box.nonce,...box.mac.bytes,...box.cipherText]);
  }
  static Future<Uint8List> decrypt(Uint8List data,String password)async{
    if(!isEncrypted(data)||data.length<headerSize)throw const FormatException('صيغة النسخة المشفرة غير صالحة');
    final salt=data.sublist(4,20),nonce=data.sublist(20,32),tag=data.sublist(32,48);
    final key=await _key(password,salt);
    try{return Uint8List.fromList(await AesGcm.with256bits().decrypt(SecretBox(data.sublist(48),nonce:nonce,mac:Mac(tag)),secretKey:key,aad:magic));}
    on SecretBoxAuthenticationError{throw StateError('كلمة المرور غير صحيحة أو النسخة تالفة');}
  }
}
