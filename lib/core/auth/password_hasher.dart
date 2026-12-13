import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:isolate';
import 'package:crypto/crypto.dart';

class PasswordHasher {
  PasswordHasher._();
  static const iterations=210000;
  static const prefix='pbkdf2-sha256';
  static bool needsUpgrade(String hash)=>!hash.startsWith('$prefix\$');
  static List<int> derive(String password,List<int> salt,int rounds){
    final mac=Hmac(sha256,utf8.encode(password));
    var u=mac.convert([...salt,0,0,0,1]).bytes;
    final output=Uint8List.fromList(u);
    for(var i=1;i<rounds;i++){
      u=mac.convert(u).bytes;
      for(var j=0;j<output.length;j++){output[j]^=u[j];}
    }
    return output;
  }
  static String hashPassword(String password){
    final rng=Random.secure();final salt=List<int>.generate(16,(_)=>rng.nextInt(256));
    final bytes=derive(password,salt,iterations);
    return '$prefix\$$iterations\$${base64UrlEncode(salt)}\$${base64UrlEncode(bytes)}';
  }
  static bool _equal(List<int> a,List<int> b){if(a.length!=b.length)return false;var diff=0;for(var i=0;i<a.length;i++){diff|=a[i]^b[i];}return diff==0;}
  static bool verifyPassword(String password,String hashedPassword){
    if(needsUpgrade(hashedPassword))return _equal(utf8.encode(sha256.convert(utf8.encode(password)).toString()),utf8.encode(hashedPassword));
    try{final parts=hashedPassword.split('\$');if(parts.length!=4)return false;final rounds=int.parse(parts[1]);if(rounds<10000||rounds>1000000)return false;final salt=base64Url.decode(parts[2]);final expected=base64Url.decode(parts[3]);if(salt.length!=16||expected.length!=32)return false;return _equal(derive(password,salt,rounds),expected);}on FormatException{return false;}
  }
  static Future<String> hashAsync(String password)=>Isolate.run(()=>hashPassword(password));
  static Future<bool> verifyAsync(String password,String hash)=>Isolate.run(()=>verifyPassword(password,hash));
}
