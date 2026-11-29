import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_service.dart';

// State management autentikasi (menggunakan Provider)
class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  StreamSubscription<User?>? _subscription;

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // True jika login ditolak karena email belum dikonfirmasi
  bool _needsConfirmation = false;

  AuthProvider(this._service) {
    // Session lama (jika ada) dibaca langsung agar user tidak perlu login ulang
    _user = _service.currentUser;
    _subscription = _service.userChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get needsConfirmation => _needsConfirmation;

  // Nama user dari metadata, jika kosong dipakai bagian depan email
  String get displayName {
    final name = _user?.userMetadata?['name'];
    if (name is String && name.trim().isNotEmpty) return name;
    return _user?.email?.split('@').first ?? '';
  }

  // Menghapus pesan error, dipanggil saat layar dibuka atau user mengetik ulang
  void clearError() {
    if (_errorMessage == null && !_needsConfirmation) return;
    _errorMessage = null;
    _needsConfirmation = false;
    notifyListeners();
  }

  // Mengembalikan true jika login berhasil
  Future<bool> signIn({required String email, required String password}) {
    return _run(() async {
      await _service.signIn(email: email.trim(), password: password);
    });
  }

  // Mengembalikan SignUpResult, atau null jika gagal (cek errorMessage)
  Future<SignUpResult?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    SignUpResult? result;
    final ok = await _run(() async {
      result = await _service.signUp(
        name: name.trim(),
        email: email.trim(),
        password: password,
      );
    });
    return ok ? result : null;
  }

  // Mengirim ulang email konfirmasi, true jika berhasil dikirim
  Future<bool> resendConfirmation(String email) {
    return _run(() => _service.resendConfirmation(email.trim()));
  }

  Future<void> signOut() async {
    await _run(() => _service.signOut());
  }

  // Membungkus aksi: mengatur loading, menangkap error, dan memberi tahu UI
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    _needsConfirmation = false;
    notifyListeners();

    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      _needsConfirmation = e.isEmailNotConfirmed;
      return false;
    } catch (_) {
      _errorMessage = 'Tidak dapat terhubung ke server. Periksa koneksi internet.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
