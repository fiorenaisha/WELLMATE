import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_flutter_app/providers/auth_provider.dart';
import 'package:praktikum_flutter_app/services/auth_service.dart';

import 'support/fake_auth_service.dart';

void main() {
  late FakeAuthService service;
  late AuthProvider provider;

  setUp(() {
    service = FakeAuthService();
    provider = AuthProvider(service);
  });

  tearDown(() => provider.dispose());

  test('awalnya belum login', () {
    expect(provider.isLoggedIn, isFalse);
    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, isNull);
  });

  test('session lama dibaca saat provider dibuat', () {
    final existing = FakeAuthService()..emitUser(FakeAuthService.buildUser());
    final p = AuthProvider(existing);
    expect(p.isLoggedIn, isTrue);
    expect(p.displayName, 'Ren');
    p.dispose();
  });

  test('signIn berhasil mengubah status menjadi login', () async {
    final ok = await provider.signIn(email: ' ren@example.com ', password: 'secret1');
    await Future<void>.delayed(Duration.zero);

    expect(ok, isTrue);
    expect(provider.isLoggedIn, isTrue);
    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, isNull);
  });

  test('signIn gagal mengisi pesan error', () async {
    service.failure = const AuthFailure(
      'Email atau password salah.',
      code: 'invalid_credentials',
    );

    final ok = await provider.signIn(email: 'ren@example.com', password: 'salah');

    expect(ok, isFalse);
    expect(provider.isLoggedIn, isFalse);
    expect(provider.errorMessage, 'Email atau password salah.');
    expect(provider.needsConfirmation, isFalse);
    expect(provider.isLoading, isFalse);
  });

  test('email belum dikonfirmasi menandai needsConfirmation', () async {
    service.failure = const AuthFailure(
      'Email belum dikonfirmasi.',
      code: 'email_not_confirmed',
    );

    await provider.signIn(email: 'ren@example.com', password: 'secret1');

    expect(provider.needsConfirmation, isTrue);

    provider.clearError();
    expect(provider.needsConfirmation, isFalse);
    expect(provider.errorMessage, isNull);
  });

  test('signUp dengan konfirmasi email mengembalikan needsEmailVerification',
      () async {
    final result = await provider.signUp(
      name: 'Ren',
      email: 'ren@example.com',
      password: 'secret1',
    );

    expect(result, SignUpResult.needsEmailVerification);
    expect(provider.isLoggedIn, isFalse);
  });

  test('signUp tanpa konfirmasi email langsung login', () async {
    service.signUpResult = SignUpResult.signedIn;

    final result = await provider.signUp(
      name: 'Ren',
      email: 'ren@example.com',
      password: 'secret1',
    );
    await Future<void>.delayed(Duration.zero);

    expect(result, SignUpResult.signedIn);
    expect(provider.isLoggedIn, isTrue);
  });

  test('signUp gagal mengembalikan null dan pesan error', () async {
    service.failure = const AuthFailure(
      'Email sudah terdaftar. Silakan login.',
      code: 'user_already_exists',
    );

    final result = await provider.signUp(
      name: 'Ren',
      email: 'ren@example.com',
      password: 'secret1',
    );

    expect(result, isNull);
    expect(provider.errorMessage, 'Email sudah terdaftar. Silakan login.');
  });

  test('resendConfirmation memanggil service', () async {
    final ok = await provider.resendConfirmation('ren@example.com');

    expect(ok, isTrue);
    expect(service.resendCalls, 1);
  });

  test('signOut menghapus status login', () async {
    service.emitUser(FakeAuthService.buildUser());
    await Future<void>.delayed(Duration.zero);
    expect(provider.isLoggedIn, isTrue);

    await provider.signOut();
    await Future<void>.delayed(Duration.zero);

    expect(provider.isLoggedIn, isFalse);
    expect(service.signOutCalls, 1);
  });
}
