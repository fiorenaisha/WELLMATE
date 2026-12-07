
import 'package:flutter/widgets.dart';

import '../features/auth/data/auth_store.dart';
import '../features/challenge/data/challenge_store.dart';
import '../features/fitconnect/data/social_store.dart';
import '../features/fittrack/data/activity_store.dart';
import '../services/supabase_service.dart';

/// Kumpulan store yang digunakan oleh seluruh modul WellMate.
class AppServices {
  AppServices({
    required this.auth,
    required this.activity,
    required this.challenges,
    required this.social,
  }) {
    // Memantau perubahan status autentikasi pengguna.
    auth.addListener(_onAuthChanged);

    // Sinkronisasi pengguna ketika aplikasi pertama dibuka.
    _onAuthChanged();
  }

  final AuthStore auth;
  final ActivityStore activity;
  final ChallengeStore challenges;
  final SocialStore social;

  // Menyimpan UUID pengguna yang terakhir terhubung.
  String? _boundUserId;
  bool _hasBoundUser = false;

  /// Menyinkronkan pengguna Supabase dengan modul WellMate.
  void _onAuthChanged() {
    final user = auth.currentUser;

    // Hanya gunakan UUID jika terdapat sesi login aktif.
    final String? userId =
        user != null && SupabaseService.isLoggedIn
            ? SupabaseService.currentUserId
            : null;

    // Perbarui binding hanya saat identitas pengguna berubah.
    if (!_hasBoundUser || userId != _boundUserId) {
      _boundUserId = userId;
      _hasBoundUser = true;

      // Hubungkan data aktivitas dengan UUID pengguna.
      activity.bindUser(
        userId,
        initialWeight: userId != null ? user?.weightKg : null,
      );

      // Hubungkan data challenge dengan UUID pengguna.
      challenges.bindUser(userId);
    }

    // Perbarui nama pengguna pada fitur FitConnect.
    if (userId != null && user != null) {
      social.setMyName(user.name);
    }
  }

  /// Hentikan listener saat AppServices tidak digunakan lagi.
  void dispose() {
    auth.removeListener(_onAuthChanged);
  }
}

/// Menyediakan akses AppServices ke seluruh widget WellMate.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.services,
    required super.child,
  });

  final AppServices services;

  /// Mengambil AppServices dari BuildContext.
  static AppServices of(BuildContext context) {
    final scope =
        context.getInheritedWidgetOfExactType<AppScope>();

    assert(
      scope != null,
      'AppScope tidak ditemukan di atas widget ini.',
    );

    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return services != oldWidget.services;
  }
}
