import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_gate.dart';
import 'features/auth/signed_in_placeholder.dart';
import 'providers/auth_provider.dart';
import 'services/auth_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi koneksi database Supabase
  await SupabaseService.initialize();

  // State global aplikasi. Provider fitur lain (misal FitTrackProvider)
  // ditambahkan ke daftar ini saat branch digabung.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WellMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // Belum login: Welcome. Sudah login: halaman utama.
      // Ganti SignedInPlaceholder dengan halaman utama asli setelah digabung.
      home: const AuthGate(signedIn: SignedInPlaceholder()),
    );
  }
}
