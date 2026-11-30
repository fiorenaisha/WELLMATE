import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

// Hasil dari proses pendaftaran akun
enum SignUpResult {
  // Akun langsung aktif dan user sudah login (konfirmasi email nonaktif)
  signedIn,

  // Akun dibuat, tetapi user harus mengonfirmasi email dulu
  needsEmailVerification,
}

// Error autentikasi yang sudah diterjemahkan ke bahasa Indonesia
class AuthFailure implements Exception {
  final String message;

  // Kode error Supabase, contoh: invalid_credentials, email_not_confirmed
  final String? code;

  const AuthFailure(this.message, {this.code});

  bool get isEmailNotConfirmed => code == 'email_not_confirmed';

  // Mengubah AuthException dari Supabase menjadi pesan yang mudah dipahami
  factory AuthFailure.fromException(AuthException e) {
    final code = e.code;
    final raw = e.message.toLowerCase();

    if (code == 'invalid_credentials' || raw.contains('invalid login')) {
      return const AuthFailure(
        'Email atau password salah.',
        code: 'invalid_credentials',
      );
    }
    if (code == 'email_not_confirmed' || raw.contains('not confirmed')) {
      return const AuthFailure(
        'Email belum dikonfirmasi. Cek inbox email kamu.',
        code: 'email_not_confirmed',
      );
    }
    if (code == 'user_already_exists' || raw.contains('already registered')) {
      return const AuthFailure(
        'Email sudah terdaftar. Silakan login.',
        code: 'user_already_exists',
      );
    }
    if (code == 'weak_password' || raw.contains('password should be')) {
      return const AuthFailure(
        'Password terlalu lemah. Gunakan minimal 6 karakter.',
        code: 'weak_password',
      );
    }
    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        raw.contains('rate limit')) {
      return const AuthFailure(
        'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.',
        code: 'rate_limit',
      );
    }
    return AuthFailure(
      'Terjadi kesalahan autentikasi. Coba lagi.',
      code: code,
    );
  }
}

// Layanan autentikasi: satu-satunya tempat yang memanggil Supabase Auth
class AuthService {
  GoTrueClient get _auth => SupabaseService.client.auth;

  // User yang sedang login (null jika belum login atau Supabase belum siap)
  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  // Stream user: berisi User saat login dan null saat logout
  Stream<User?> get userChanges {
    try {
      return _auth.onAuthStateChange.map((state) => state.session?.user);
    } catch (_) {
      return const Stream<User?>.empty();
    }
  }

  // Mendaftarkan akun baru, nama disimpan di metadata user
  Future<SignUpResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      // Supabase mengembalikan identities kosong jika email sudah terdaftar
      // (saat konfirmasi email aktif, error tidak dilempar demi keamanan)
      if (res.user != null && (res.user!.identities?.isEmpty ?? false)) {
        throw const AuthFailure(
          'Email sudah terdaftar. Silakan login.',
          code: 'user_already_exists',
        );
      }

      return res.session != null
          ? SignUpResult.signedIn
          : SignUpResult.needsEmailVerification;
    } on AuthException catch (e) {
      throw AuthFailure.fromException(e);
    }
  }

  // Login menggunakan email dan password
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthFailure.fromException(e);
    }
  }

  // Mengirim ulang email konfirmasi pendaftaran
  Future<void> resendConfirmation(String email) async {
    try {
      await _auth.resend(type: OtpType.signup, email: email);
    } on AuthException catch (e) {
      throw AuthFailure.fromException(e);
    }
  }

  // Logout dan menghapus session lokal
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException catch (e) {
      throw AuthFailure.fromException(e);
    }
  }
}
