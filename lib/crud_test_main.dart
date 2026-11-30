
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/crud_test_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Kalau muncul error "no named parameter anonKey", ganti anonKey
  // menjadi publishableKey (sesuai slide materi).
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  runApp(const MaterialApp(home: CrudTestPage()));
}