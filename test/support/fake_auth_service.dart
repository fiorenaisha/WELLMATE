import 'dart:async';

import 'package:praktikum_flutter_app/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Service tiruan agar tes tidak membutuhkan koneksi Supabase
class FakeAuthService implements AuthService {
  final StreamController<User?> _controller =
      StreamController<User?>.broadcast();

  User? _current;

  // Jika diisi, aksi berikutnya melempar error ini
  AuthFailure? failure;

  SignUpResult signUpResult = SignUpResult.needsEmailVerification;

  int signInCalls = 0;
  int signUpCalls = 0;
  int resendCalls = 0;
  int signOutCalls = 0;

  static User buildUser({String email = 'ren@example.com', String name = 'Ren'}) {
    return User(
      id: 'user-1',
      appMetadata: const {},
      userMetadata: {'name': name},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
      email: email,
    );
  }

  // Mensimulasikan perubahan session dari Supabase
  void emitUser(User? user) {
    _current = user;
    _controller.add(user);
  }

  @override
  User? get currentUser => _current;

  @override
  Stream<User?> get userChanges => _controller.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    if (failure != null) throw failure!;
    emitUser(buildUser(email: email));
  }

  @override
  Future<SignUpResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    signUpCalls++;
    if (failure != null) throw failure!;
    if (signUpResult == SignUpResult.signedIn) {
      emitUser(buildUser(email: email, name: name));
    }
    return signUpResult;
  }

  @override
  Future<void> resendConfirmation(String email) async {
    resendCalls++;
    if (failure != null) throw failure!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    emitUser(null);
  }
}
