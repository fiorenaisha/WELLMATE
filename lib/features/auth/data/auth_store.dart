import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/storage/local_store.dart';
import 'user_profile.dart';

/// Pengelola autentikasi pengguna WellMate.
class AuthStore extends ChangeNotifier {
  AuthStore(this._store) {
    _subscription = _auth.onAuthStateChange.listen(
      (state) {
        final session = state.session;

        if (state.event == AuthChangeEvent.signedOut || session == null) {
          _current = null;
        } else {
          _pendingConfirmationEmail = null;
          _restoreProfile(session.user);
        }

        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Supabase Auth error: $error');
      },
    );
  }

  final LocalStore _store;
  final GoTrueClient _auth = Supabase.instance.client.auth;

  late final StreamSubscription<AuthState> _subscription;

  UserProfile? _current;
  String? _pendingConfirmationEmail;

  /// Profil pengguna yang sedang login.
  UserProfile? get currentUser => _current;

  /// Status login berdasarkan sesi Supabase.
  bool get isLoggedIn => _auth.currentSession != null && _current != null;

  /// UUID pengguna dari Supabase Authentication.
  String? get userId => _auth.currentSession?.user.id;

  /// Email yang menunggu konfirmasi.
  String? get pendingConfirmationEmail => _pendingConfirmationEmail;

  String _profileKey(String id) => 'wm.profile.$id';

  static String _normalize(String email) => email.trim().toLowerCase();

  /// Memulihkan sesi ketika aplikasi dibuka.
  void load() {
    _restoreProfile(_auth.currentSession?.user);
    notifyListeners();
  }

  /// Mengubah metadata Supabase menjadi UserProfile.
  Map<String, dynamic> _metadataToProfile(Map<String, dynamic> metadata) {
    return {
      'name': metadata['nama'] ?? metadata['name'] ?? '',
      'gender': metadata['jenis_kelamin'] ?? 'Male',
      'age': metadata['umur'] ?? 20,
      'birthday': metadata['tanggal_lahir'],
      'heightCm': metadata['tinggi_badan_cm'] ?? 170,
      'weightKg': metadata['berat_badan_kg'] ?? 65,
      'goalWeightKg': metadata['target_berat_kg'],
      'goal': metadata['tujuan'] ?? 'Gain muscle',
      'focusAreas': metadata['fokus_area'] ?? <String>[],
      'activityLevel': metadata['tingkat_aktivitas'] ?? 'Moderately active',
      'motivations': metadata['motivasi'] ?? <String>[],
      'places': metadata['tempat_latihan'] ?? <String>[],
      'commitment': metadata['komitmen'] ?? 'At least 3 months',
      'trainingDays': metadata['hari_latihan'] ?? <int>[0, 2, 4, 5],
    };
  }

  /// Memulihkan profil pengguna dari metadata dan cache lokal.
  void _restoreProfile(User? user) {
    if (user == null) {
      _current = null;
      return;
    }

    final metadata = user.userMetadata ?? <String, dynamic>{};

    final saved = _store.readMap(_profileKey(user.id));

    final profileData = <String, dynamic>{
      ..._metadataToProfile(metadata),
      ...?saved,
      'email': user.email ?? '',
    };

    _current = UserProfile.fromJson(profileData);
  }

  /// REGISTER
  /// Membuat akun Supabase dan mengirim data onboarding.
  Future<String?> register({
    required String email,
    required String password,
    required UserProfile profile,
  }) async {
    try {
      final normalized = _normalize(email);

      _pendingConfirmationEmail = null;

      // Salin profil tanpa mengubah objek asli onboarding.
      final newProfile = profile.copy();
      newProfile.email = normalized;

      // Metadata akan dibaca oleh trigger handle_new_user().
      final result = await _auth.signUp(
        email: normalized,
        password: password,
        data: newProfile.toSignUpMetadata(),
      );

      if (result.user == null) {
        return 'Pendaftaran belum berhasil.';
      }

      final session = result.session;

      if (session != null) {
        // Akun berhasil dibuat dan sesi tersedia.
        // Simpan cache hanya jika benar-benar login.
        try {
          await _store.writeMap(
            _profileKey(session.user.id),
            newProfile.toJson(),
          );
        } catch (e) {
          // Gagal menyimpan cache tidak berarti
          // registrasi Supabase gagal.
          debugPrint('Gagal menyimpan cache profil: $e');
        }

        _current = newProfile;
        _pendingConfirmationEmail = null;
      } else {
        // Confirm Email aktif:
        // akun belum mempunyai sesi login.
        _current = null;
        _pendingConfirmationEmail = normalized;
      }

      notifyListeners();
      return null;
    } on AuthException catch (e) {
      debugPrint('Register Auth error: ${e.message}');
      return e.message;
    } catch (e) {
      debugPrint('Register error: $e');
      return 'Pendaftaran gagal: $e';
    }
  }

  /// LOGIN
  /// Autentikasi menggunakan Supabase.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithPassword(
        email: _normalize(email),
        password: password,
      );

      final session = result.session;

      if (session == null) {
        return 'Login gagal. Periksa verifikasi email.';
      }

      _pendingConfirmationEmail = null;
      _restoreProfile(session.user);

      notifyListeners();
      return null;
    } on AuthException catch (e) {
      debugPrint('Login Auth error: ${e.message}');
      return e.message;
    } catch (e) {
      debugPrint('Login error: $e');
      return 'Login gagal: $e';
    }
  }

  /// LOGOUT
  /// Mengakhiri sesi pengguna di Supabase.
  Future<void> logout() async {
    await _auth.signOut();

    _current = null;
    _pendingConfirmationEmail = null;

    notifyListeners();
  }

  /// UPDATE PROFILE
  /// Sementara disimpan ke cache lokal.
  ///
  /// Sinkronisasi ke tabel profiles dan user_profiles
  /// akan dilakukan pada tahap CRUD Profile.
  Future<void> updateProfile(void Function(UserProfile p) change) async {
    final user = _auth.currentSession?.user;
    final current = _current;

    if (user == null || current == null) {
      return;
    }

    final updated = current.copy();
    change(updated);

    await _store.writeMap(_profileKey(user.id), updated.toJson());

    _current = updated;
    notifyListeners();
  }

  /// DELETE ACCOUNT
  /// Membutuhkan implementasi backend yang aman.
  Future<void> deleteAccount() async {
    throw UnsupportedError(
      'Penghapusan akun Supabase belum diimplementasikan.',
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
