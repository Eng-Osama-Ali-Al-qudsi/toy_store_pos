import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_store_pos/features/retail/domain/backup_cipher.dart';

void main(){
  test('encrypted envelope roundtrip and tamper rejection',()async{
    const password='synthetic-test-password';
    final input=Uint8List.fromList([1,2,3,4,5]);
    final encrypted=await BackupCipher.encrypt(input,password);
    expect(BackupCipher.isEncrypted(encrypted),isTrue);
    expect(await BackupCipher.decrypt(encrypted,password),input);
    final damaged=Uint8List.fromList(encrypted);damaged[damaged.length-1]^=1;
    await expectLater(BackupCipher.decrypt(damaged,password),throwsA(isA<StateError>()));
    await expectLater(BackupCipher.decrypt(encrypted,'another-test-password'),throwsA(isA<StateError>()));
  },timeout:const Timeout(Duration(minutes:5)));
  test('reject short passphrase',()async{
    await expectLater(BackupCipher.encrypt([1,2,3],'short'),throwsArgumentError);
  });
}
