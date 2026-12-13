import 'package:flutter_test/flutter_test.dart';
import 'package:toy_store_pos/features/retail/domain/retail_rules.dart';
import 'package:toy_store_pos/core/auth/password_hasher.dart';

void main() {
  group('Exact input / quantity rules', () {
    test('minor units and safe multiplication', () {
      expect(RetailRules.scaled('0.10', 2), 10);
      expect(RetailRules.lineMinor(10, 3), 30);
      expect(RetailRules.minor(0.1 + 0.2), 30);
      expect(() => RetailRules.scaled('1.001', 2), throwsFormatException);
      expect(() => RetailRules.lineMinor(9000000000000, 1000000000), throwsFormatException);
    });
    test('carton and fractional kg convert into integral base', () {
      expect(RetailRules.baseQuantity('2', 24, 1), 48);
      expect(RetailRules.baseQuantity('0.250', 1000, 1), 250);
      expect(() => RetailRules.baseQuantity('0.0005', 1000, 1), throwsFormatException);
      expect(() => RetailRules.baseQuantity('0', 1, 1), throwsFormatException);
      expect(() => RetailRules.baseQuantity('1', 1, 0), throwsFormatException);
    });
    test('required and typed fields', () {
      final f = <String,Object?>{'name':'Size','kind':'choice','required':1,'options':'["42","43"]','pattern':''};
      expect(RetailRules.validateField(f,'42'),'42');
      expect(() => RetailRules.validateField(f,''), throwsFormatException);
      expect(() => RetailRules.validateField(f,'44'), throwsFormatException);
      expect(() => RetailRules.validateField({...f,'kind':'date'},'2026-02-30'), throwsFormatException);
      expect(RetailRules.validateField({...f,'kind':'time'},'23:45'),'23:45');
      expect(() => RetailRules.validateField({...f,'kind':'time'},'25:00'), throwsFormatException);
    });
  });
  group('Password migration', () {
    test('legacy SHA256 and reference PBKDF2 vector', () {
      const legacy='5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8';
      expect(PasswordHasher.needsUpgrade(legacy),isTrue);
      expect(PasswordHasher.verifyPassword('password',legacy),isTrue);
      expect(PasswordHasher.verifyPassword('wrong',legacy),isFalse);
      final result=PasswordHasher.derive('password',[115,97,108,116],2).map((b)=>b.toRadixString(16).padLeft(2,'0')).join();
      expect(result,'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43');
    });
    test('salted hash and verification', () async {
      final first=await PasswordHasher.hashAsync('synthetic-password');
      final second=await PasswordHasher.hashAsync('synthetic-password');
      expect(first,isNot(second));
      expect(PasswordHasher.needsUpgrade(first),isFalse);
      expect(await PasswordHasher.verifyAsync('synthetic-password',first),isTrue);
      expect(await PasswordHasher.verifyAsync('wrong',first),isFalse);
    });
  });
}
