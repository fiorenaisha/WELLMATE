import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_flutter_app/features/auth/auth_validators.dart';

void main() {
  group('AuthValidators.email', () {
    test('kosong ditolak', () {
      expect(AuthValidators.email(''), 'Masukkan email.');
      expect(AuthValidators.email('   '), 'Masukkan email.');
      expect(AuthValidators.email(null), 'Masukkan email.');
    });

    test('format salah ditolak', () {
      expect(AuthValidators.email('ren'), 'Format email belum valid.');
      expect(AuthValidators.email('ren@'), 'Format email belum valid.');
      expect(AuthValidators.email('ren@mail'), 'Format email belum valid.');
    });

    test('format benar diterima', () {
      expect(AuthValidators.email('ren@mail.com'), isNull);
      expect(AuthValidators.email('  ren@mail.com  '), isNull);
    });
  });

  group('AuthValidators.name', () {
    test('kosong atau terlalu pendek ditolak', () {
      expect(AuthValidators.name(''), 'Masukkan nama.');
      expect(AuthValidators.name('a'), 'Nama minimal 2 karakter.');
    });

    test('nama valid diterima', () {
      expect(AuthValidators.name('Ren'), isNull);
    });
  });

  group('AuthValidators password', () {
    test('login: hanya cek tidak kosong', () {
      expect(AuthValidators.loginPassword(''), 'Masukkan password.');
      expect(AuthValidators.loginPassword('abc'), isNull);
    });

    test('register: minimal 6 karakter', () {
      expect(AuthValidators.registerPassword(''), 'Masukkan password.');
      expect(
        AuthValidators.registerPassword('12345'),
        'Password minimal 6 karakter.',
      );
      expect(AuthValidators.registerPassword('123456'), isNull);
    });

    test('konfirmasi harus sama', () {
      expect(AuthValidators.confirmPassword('', 'abcdef'),
          'Masukkan ulang password.');
      expect(AuthValidators.confirmPassword('abcdeg', 'abcdef'),
          'Kedua password harus sama.');
      expect(AuthValidators.confirmPassword('abcdef', 'abcdef'), isNull);
    });
  });
}
