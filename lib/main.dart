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
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  // Inisialisasi koneksi Supabase (dari branch feature/fittrack-nutrifit).
  // Hanya koneksi: aplikasi belum membaca/menulis tabel Supabase.
  await SupabaseService.initialize();

  final store = await LocalStore.open();
  final auth = AuthStore(store)..load();

  final services = AppServices(
    auth: auth,
    activity: ActivityStore(store),
    challenges: ChallengeStore(store),
    social: SocialStore(),
  );

  runApp(AppScope(services: services, child: const WellMateApp()));
}
