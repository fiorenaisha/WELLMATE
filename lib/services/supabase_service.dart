import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Layanan koneksi database Supabase
class SupabaseService {
  // Kredensial project Supabase WellMate
  static const String supabaseUrl = 'https://zxpqhonlyirpdmckvlmu.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_7Bnum3DCjs5Zgdkg5ZLc7A_SY9pxnVS';

  // Inisialisasi koneksi awal ke Supabase
  static Future<void> initialize() async {
    // Menghindari error jika kredensial belum diisi
    if (supabaseUrl.contains('YOUR_PROJECT_ID')) {
      debugPrint('PERINGATAN: Supabase URL dan Anon Key belum diisi di lib/services/supabase_service.dart');
      return;
    }

    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
      debugPrint('Koneksi Supabase berhasil diinisialisasi!');
    } catch (e) {
      debugPrint('Gagal menghubungkan ke Supabase: $e');
    }
  }

  // Mengakses client Supabase untuk operasi database (CRUD)
  static SupabaseClient get client => Supabase.instance.client;

  // Dari feature/supabase-connection: uji koneksi ke tabel connection_test
  static Future<int> testConnection() async {
    final data = await client.from('connection_test').select('id').limit(1);
    return data.length;
  }
}