
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client =>
      Supabase.instance.client;

  static Future<int> testConnection() async {
    final data = await client
        .from('connection_test')
        .select('id')
        .limit(1);

    return data.length;
  }
}
