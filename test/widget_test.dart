import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_flutter_app/app/app_scope.dart';
import 'package:praktikum_flutter_app/core/storage/local_store.dart';
import 'package:praktikum_flutter_app/core/theme/app_theme.dart';
import 'package:praktikum_flutter_app/features/auth/data/auth_store.dart';
import 'package:praktikum_flutter_app/features/auth/data/user_profile.dart';
import 'package:praktikum_flutter_app/features/auth/presentation/welcome_screen.dart';
import 'package:praktikum_flutter_app/features/challenge/data/challenge_store.dart';
import 'package:praktikum_flutter_app/features/fitconnect/data/social_store.dart';
import 'package:praktikum_flutter_app/features/fittrack/data/activity_store.dart';
import 'package:praktikum_flutter_app/features/nutrifit/data/recipes.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppServices> _services() async {
  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.open();
  final auth = AuthStore(store)..load();
  return AppServices(
    auth: auth,
    activity: ActivityStore(store),
    challenges: ChallengeStore(store),
    social: SocialStore(),
  );
}

void main() {
  group('AuthStore (akun lokal)', () {
    test('register lalu login dengan password benar & salah', () async {
      final s = await _services();
      final error = await s.auth.register(
        email: 'Maul@Mail.com',
        password: 'rahasia123',
        profile: UserProfile(name: 'Maul'),
      );
      expect(error, isNull);
      expect(s.auth.currentUser?.email, 'maul@mail.com');

      await s.auth.logout();
      expect(s.auth.isLoggedIn, isFalse);

      expect(await s.auth.login(email: 'maul@mail.com', password: 'salah'), isNotNull);
      expect(await s.auth.login(email: 'maul@mail.com', password: 'rahasia123'), isNull);
      expect(s.auth.currentUser?.name, 'Maul');
    });

    test('email yang sama tidak bisa didaftarkan dua kali', () async {
      final s = await _services();
      await s.auth.register(email: 'a@b.co', password: '123456', profile: UserProfile());
      final error = await s.auth.register(email: 'a@b.co', password: '123456', profile: UserProfile());
      expect(error, isNotNull);
    });
  });

  group('ActivityStore', () {
    test('streak, kalori hari ini, dan total', () async {
      final s = await _services();
      await s.auth.register(email: 'x@y.co', password: '123456', profile: UserProfile(weightKg: 70));
      final now = DateTime.now();
      for (final daysAgo in [0, 1, 2]) {
        await s.activity.addWorkout(WorkoutLog(
          date: now.subtract(Duration(days: daysAgo)),
          programId: 'insane-six-pack',
          programName: 'Insane Six Pack',
          calories: 95,
          minutes: 10,
          exercises: 12,
        ));
      }
      expect(s.activity.currentStreak, 3);
      expect(s.activity.bestStreak, 3);
      expect(s.activity.caloriesToday, 95);
      expect(s.activity.totalMinutes, 30);
      expect(s.activity.currentWeight, 70);
    });
  });

  group('ChallengeStore', () {
    test('join dan check-in menambah progres', () async {
      final s = await _services();
      await s.auth.register(email: 'c@d.co', password: '123456', profile: UserProfile());
      await s.challenges.join('push-up-30');
      await s.challenges.checkIn('push-up-30', 18);
      final p = s.challenges.progressOf('push-up-30')!;
      expect(p.checkIns.length, 1);
      expect(p.totalReps, 18);
      expect(p.checkedInToday, isTrue);
    });
  });

  group('NutriFit', () {
    test('filter budget bisa menghasilkan daftar kosong (empty state)', () {
      const budget = BudgetRange('10k - 20k', 10, 20);
      expect(Recipes.inCategory('Breakfast', budget: budget).map((r) => r.name), ['Tofu Scramble', 'Protein Pasta Salad']);
      expect(Recipes.inCategory('Soup'), isEmpty);
    });
  });

  testWidgets('Welcome screen menampilkan Get Started & Log in', (tester) async {
    final services = await _services();
    await tester.pumpWidget(
      AppScope(
        services: services,
        child: MaterialApp(theme: AppTheme.dark(), home: const WelcomeScreen()),
      ),
    );
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Better Living.'), findsOneWidget);
  });
}
