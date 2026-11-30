import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_gate.dart';
import 'features/fittrack/fittrack_entry.dart';
import 'providers/auth_provider.dart';
import 'providers/fittrack_provider.dart';
import 'services/auth_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi koneksi database Supabase
  await SupabaseService.initialize();

  // State global aplikasi (Provider)
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())),
        ChangeNotifierProvider(create: (_) => FitTrackProvider()),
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
      // Scroll bouncing tanpa efek stretch di seluruh aplikasi
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.darkTheme,
      // Belum login: Welcome. Sudah login: FitTrack (memuat progres user).
      home: const AuthGate(signedIn: FitTrackEntry()),
    );
  }
}

/// Custom ScrollBehavior untuk menghilangkan efek stretch overscroll (melar)
/// dan menerapkan BouncingScrollPhysics yang smooth di seluruh aplikasi.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Mengembalikan child langsung tanpa membungkusnya dengan StretchingOverscrollIndicator
    return child;
  }
}