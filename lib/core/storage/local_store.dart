import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Pembungkus SharedPreferences untuk menyimpan data JSON di perangkat.
///
/// Semua data aplikasi (akun lokal, profil, riwayat latihan, challenge,
/// pengaturan) disimpan di sini. Supabase tidak disentuh.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStore(prefs);
  }

  Map<String, dynamic>? readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Data rusak: abaikan agar aplikasi tetap jalan.
    }
    return null;
  }

  Future<void> writeMap(String key, Map<String, dynamic> value) {
    return _prefs.setString(key, jsonEncode(value));
  }

  String? readString(String key) => _prefs.getString(key);

  Future<void> writeString(String key, String value) {
    return _prefs.setString(key, value);
  }

  Future<void> remove(String key) => _prefs.remove(key);
}
