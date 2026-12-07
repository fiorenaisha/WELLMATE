import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Layanan koneksi Supabase untuk aplikasi WellMate.
class SupabaseService {
  // Konfigurasi project Supabase WellMate.
  static const String supabaseUrl =
      'https://zxpqhonlyirpdmckvlmu.supabase.co';

  static const String supabasePublishableKey =
      'sb_publishable_7Bnum3DCjs5Zgdkg5ZLc7A_SY9pxnVS';

  /// Inisialisasi Supabase sebelum aplikasi dijalankan.
  static Future<void> initialize() async {
    // Memastikan konfigurasi Supabase valid.
    if (!supabaseUrl.startsWith('https://') ||
        !supabasePublishableKey.startsWith('sb_publishable_')) {
      throw StateError(
        'Konfigurasi Supabase WellMate belum valid.',
      );
    }

    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabasePublishableKey,
      );

      debugPrint('Supabase berhasil diinisialisasi!');
    } catch (e) {
      debugPrint('Gagal menginisialisasi Supabase: $e');
      rethrow;
    }
  }

  /// Mengakses Supabase Client untuk Auth, CRUD, dan Storage.
  static SupabaseClient get client =>
      Supabase.instance.client;

  /// Mendapatkan ID pengguna yang sedang login.
  static String? get currentUserId =>
      client.auth.currentUser?.id;

  /// Memeriksa apakah pengguna memiliki sesi login.
  static bool get isLoggedIn =>
      client.auth.currentSession != null;
}
