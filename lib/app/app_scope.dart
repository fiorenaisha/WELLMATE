import 'package:flutter/widgets.dart';

import '../features/auth/data/auth_store.dart';
import '../features/challenge/data/challenge_store.dart';
import '../features/fitconnect/data/social_store.dart';
import '../features/fittrack/data/activity_store.dart';

/// Kumpulan store yang dipakai semua modul.
class AppServices {
  AppServices({
    required this.auth,
    required this.activity,
    required this.challenges,
    required this.social,
  }) {
    auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  final AuthStore auth;
  final ActivityStore activity;
  final ChallengeStore challenges;
  final SocialStore social;

  String? _boundEmail;

  /// Saat pengguna berganti, muat data milik pengguna tersebut.
  void _onAuthChanged() {
    final user = auth.currentUser;
    final email = user?.email;
    if (email != _boundEmail) {
      _boundEmail = email;
      activity.bindUser(email, initialWeight: user?.weightKg);
      challenges.bindUser(email);
    }
    if (user != null) social.setMyName(user.name);
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di atas widget ini.');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
