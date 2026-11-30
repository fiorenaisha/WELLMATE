import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
<<<<<<< HEAD

import 'features/auth/auth_gate.dart';
import 'features/fittrack/fittrack_entry.dart';
import 'providers/auth_provider.dart';
import 'providers/fittrack_provider.dart';
import 'services/auth_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
=======
import 'features/fittrack/fittrackscreen.dart';
import 'providers/fittrack_provider.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

void main() async {
>>>>>>> origin/feature/fittrack-nutrifit
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi koneksi database Supabase
  await SupabaseService.initialize();

<<<<<<< HEAD
  // State global aplikasi (Provider)
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())),
        ChangeNotifierProvider(create: (_) => FitTrackProvider()),
      ],
=======
  // Membungkus MyApp dengan ChangeNotifierProvider untuk state global
  runApp(
    ChangeNotifierProvider(
      create: (_) => FitTrackProvider(),
>>>>>>> origin/feature/fittrack-nutrifit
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
<<<<<<< HEAD
      // Scroll bouncing tanpa efek stretch di seluruh aplikasi
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.darkTheme,
      // Belum login: Welcome. Sudah login: FitTrack (memuat progres user).
      home: const AuthGate(signedIn: FitTrackEntry()),
=======
      // Mengatur scroll agar smooth (bouncing) dan menonaktifkan efek stretch di seluruh aplikasi
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.darkTheme,
      home: const FitTrackScreen(),
>>>>>>> origin/feature/fittrack-nutrifit
    );
  }
}

/// Custom ScrollBehavior untuk menghilangkan efek stretch overscroll (melar)
/// dan menerapkan BouncingScrollPhysics yang smooth di seluruh aplikasi.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();
<<<<<<< HEAD
=======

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

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;
>>>>>>> origin/feature/fittrack-nutrifit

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