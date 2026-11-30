
import 'package:supabase_flutter/supabase_flutter.dart';

class WeightLogService {
  final SupabaseClient _db = Supabase.instance.client;

  // CREATE - tambah catatan berat badan
  Future<void> create(double beratKg) async {
    await _db.from('weight_logs').insert({'berat_badan_kg': beratKg});
  }

  // READ - ambil semua catatan milik user yang login (RLS menyaring otomatis)
  Future<List<Map<String, dynamic>>> read() async {
    final data = await _db
        .from('weight_logs')
        .select()
        .order('tanggal', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  // UPDATE - ubah berat badan pada satu catatan
  Future<void> update(String id, double beratKg) async {
    await _db
        .from('weight_logs')
        .update({'berat_badan_kg': beratKg})
        .eq('weight_log_id', id);
  }

  // DELETE - hapus satu catatan
  Future<void> delete(String id) async {
    await _db.from('weight_logs').delete().eq('weight_log_id', id);
  }
}