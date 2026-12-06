
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/app_scope.dart';
import 'core/storage/local_store.dart';
import 'features/auth/data/auth_store.dart';
import 'features/challenge/data/challenge_store.dart';
import 'features/fitconnect/data/social_store.dart';
import 'features/fittrack/data/activity_store.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  // 1. Inisialisasi Flutter.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Pengaturan tampilan aplikasi.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.light,
  );

  // 3. Inisialisasi Supabase.
  // SDK memulihkan sesi Auth yang masih tersimpan.
  await SupabaseService.initialize();

  // 4. Inisialisasi penyimpanan lokal.
  // Masih dibutuhkan FitTrack dan Challenge
  // selama CRUD Supabase belum selesai.
  final localStore = await LocalStore.open();

  // 5. Inisialisasi Authentication.
  final auth = AuthStore(localStore);
  auth.load();

  // 6. Inisialisasi seluruh layanan WellMate.
  final services = AppServices(
    auth: auth,
    activity: ActivityStore(localStore),
    challenges: ChallengeStore(localStore),
    social: SocialStore(),
  );

  // 7. Jalankan aplikasi WellMate.
  runApp(
    AppScope(
      services: services,
      child: const WellMateApp(),
    ),
  );
}
