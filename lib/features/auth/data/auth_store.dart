import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../../../core/storage/local_store.dart';
import 'user_profile.dart';

/// Akun lokal di perangkat (mock auth).
///
/// Sesuai keputusan proyek, Supabase tidak diubah, jadi login/register
/// disimpan di perangkat. Password disimpan sebagai hash SHA-256 + salt,
/// bukan teks asli. Untuk produksi, ganti kelas ini dengan Supabase Auth
/// tanpa mengubah layar (layar hanya memanggil register/login/logout).
class AuthStore extends ChangeNotifier {
  AuthStore(this._store);

  final LocalStore _store;

  static const String _accountsKey = 'wm.accounts';
  static const String _sessionKey = 'wm.session';

  final Map<String, _Account> _accounts = {};
  UserProfile? _current;

  UserProfile? get currentUser => _current;
  bool get isLoggedIn => _current != null;

  void load() {
    final raw = _store.readMap(_accountsKey) ?? {};
    _accounts.clear();
    raw.forEach((email, value) {
      if (value is Map<String, dynamic>) {
        _accounts[email] = _Account.fromJson(value);
      }
    });
    final session = _store.readString(_sessionKey);
    if (session != null && _accounts.containsKey(session)) {
      _current = _accounts[session]!.profile;
    }
  }

  static String _normalize(String email) => email.trim().toLowerCase();

  static String _hash(String email, String password) {
    final bytes = utf8.encode('wellmate::$email::$password');
    return sha256.convert(bytes).toString();
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> register({
    required String email,
    required String password,
    required UserProfile profile,
  }) async {
    final key = _normalize(email);
    if (_accounts.containsKey(key)) {
      return 'Email ini sudah terdaftar. Silakan login.';
    }
    profile.email = key;
    _accounts[key] = _Account(passwordHash: _hash(key, password), profile: profile);
    await _persist();
    await _store.writeString(_sessionKey, key);
    _current = profile;
    notifyListeners();
    return null;
  }

  Future<String?> login({required String email, required String password}) async {
    final key = _normalize(email);
    final account = _accounts[key];
    if (account == null) {
      return 'Akun dengan email ini belum terdaftar.';
    }
    if (account.passwordHash != _hash(key, password)) {
      return 'Password salah.';
    }
    await _store.writeString(_sessionKey, key);
    _current = account.profile;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await _store.remove(_sessionKey);
    _current = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    final user = _current;
    if (user == null) return;
    _accounts.remove(user.email);
    await _persist();
    await _store.remove(_sessionKey);
    _current = null;
    notifyListeners();
  }

  Future<void> updateProfile(void Function(UserProfile p) change) async {
    final user = _current;
    if (user == null) return;
    change(user);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() {
    final map = <String, dynamic>{};
    _accounts.forEach((k, v) => map[k] = v.toJson());
    return _store.writeMap(_accountsKey, map);
  }
}

class _Account {
  _Account({required this.passwordHash, required this.profile});

  final String passwordHash;
  final UserProfile profile;

  Map<String, dynamic> toJson() => {
        'passwordHash': passwordHash,
        'profile': profile.toJson(),
      };

  factory _Account.fromJson(Map<String, dynamic> j) => _Account(
        passwordHash: (j['passwordHash'] ?? '') as String,
        profile: UserProfile.fromJson(
          (j['profile'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
        ),
      );
}
