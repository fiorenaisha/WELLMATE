import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

// State management untuk menyimpan progres FitTrack secara global (menggunakan Provider)
class FitTrackProvider extends ChangeNotifier {
  // Status challenge yang diikuti berdasarkan ID challenge
  final Map<String, bool> _joinedChallenges = {};
  final Map<String, String> _participantIds = {};
  final Map<String, int> _challengeCheckIns = {};
  final Map<String, int> _challengeTotalReps = {};
  final Map<String, int> _challengeCalories = {};
  final Map<String, bool> _checkedInToday = {};

  // Data riwayat berat badan (kg) untuk grafik dan tabel weight_logs
  final List<double> _weightEntries = [
    64.5,
    64.2,
    65.0,
    65.8,
    63.0,
    63.4,
    65.5,
    62.2,
  ];

  // Data streak mingguan (WE, TH, FR, SA, SU, MO, TU)
  int _streakCount = 1;
  final List<bool> _weeklyActiveDays = [
    false,
    false,
    false,
    false,
    false,
    false,
    true, // TU aktif
  ];

  // Mengambil ID user yang sedang login dari Supabase Auth (null jika belum login)
  String? get _currentUserId {
    try {
      return SupabaseService.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  // Format tanggal YYYY-MM-DD sesuai tipe kolom date di PostgreSQL/Supabase
  String _todayDate() => DateTime.now().toIso8601String().split('T').first;

  // Getter streak, hari aktif, dan berat badan
  int get streakCount => _streakCount;
  List<bool> get weeklyActiveDays => _weeklyActiveDays;
  List<double> get weightEntries => List.unmodifiable(_weightEntries);
  double get latestWeight =>
      _weightEntries.isNotEmpty ? _weightEntries.last : 0.0;

  // Mengecek apakah user sudah bergabung ke challenge tertentu
  bool isChallengeJoined(String challengeId) =>
      _joinedChallenges[challengeId] ?? false;

  // Mengecek apakah user sudah check-in hari ini pada challenge tertentu
  bool isCheckedInToday(String challengeId) =>
      _checkedInToday[challengeId] ?? false;

  // Mengambil jumlah check-in, repetisi, kalori, dan persentase progres challenge
  int getCheckInDays(String challengeId) => _challengeCheckIns[challengeId] ?? 0;
  int getTotalReps(String challengeId) => _challengeTotalReps[challengeId] ?? 0;
  int getTotalCalories(String challengeId) =>
      _challengeCalories[challengeId] ?? 0;

  double getProgressRatio(String challengeId, int totalDays) {
    final days = getCheckInDays(challengeId);
    if (totalDays <= 0) return 0.0;
    return (days / totalDays).clamp(0.0, 1.0);
  }

  // Memuat seluruh progres user dari Supabase setelah fitur login aktif
  Future<void> loadUserProgress() async {
    final userId = _currentUserId;
    if (userId == null) return;

    try {
      // 1. Ambil riwayat berat badan dari tabel weight_logs
      final weightRows = await SupabaseService.client
          .from('weight_logs')
          .select('berat_badan_kg')
          .eq('user_id', userId)
          .order('tanggal', ascending: true);

      if (weightRows.isNotEmpty) {
        _weightEntries
          ..clear()
          ..addAll(
            weightRows.map(
              (row) => (row['berat_badan_kg'] as num).toDouble(),
            ),
          );
      }

      // 2. Ambil daftar challenge yang diikuti dari tabel challenge_participants
      final participantRows = await SupabaseService.client
          .from('challenge_participants')
          .select('participant_id, challenge_id')
          .eq('user_id', userId);

      for (final row in participantRows) {
        final challengeId = row['challenge_id'] as String;
        final participantId = row['participant_id'] as String;
        _joinedChallenges[challengeId] = true;
        _participantIds[challengeId] = participantId;

        // 3. Ambil riwayat check-in dari tabel challenge_checkins
        final checkinRows = await SupabaseService.client
            .from('challenge_checkins')
            .select('hari_ke, repetisi, kalori_terbakar, tanggal')
            .eq('participant_id', participantId);

        var totalReps = 0;
        var totalCalories = 0;
        var checkedToday = false;
        final today = _todayDate();

        for (final checkin in checkinRows) {
          totalReps += (checkin['repetisi'] as num?)?.toInt() ?? 0;
          totalCalories += (checkin['kalori_terbakar'] as num?)?.toInt() ?? 0;
          if (checkin['tanggal'] == today) {
            checkedToday = true;
          }
        }

        _challengeCheckIns[challengeId] = checkinRows.length;
        _challengeTotalReps[challengeId] = totalReps;
        _challengeCalories[challengeId] = totalCalories;
        _checkedInToday[challengeId] = checkedToday;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Info: Gagal memuat data dari Supabase ($e)');
    }
  }

  // Aksi mencatat berat badan baru ke state lokal dan tabel weight_logs
  Future<void> addWeightLog(double beratBadanKg) async {
    _weightEntries.add(beratBadanKg);
    notifyListeners();

    final userId = _currentUserId;
    if (userId == null) return;

    try {
      await SupabaseService.client.from('weight_logs').insert({
        'user_id': userId,
        'tanggal': _todayDate(),
        'berat_badan_kg': beratBadanKg,
      });
    } catch (e) {
      debugPrint('Info: Berat badan tersimpan lokal (Supabase skip: $e)');
    }
  }

  // Aksi bergabung ke challenge dan menyimpan ke tabel challenge_participants
  Future<void> joinChallenge(String challengeId) async {
    _joinedChallenges[challengeId] = true;
    notifyListeners();

    final userId = _currentUserId;
    if (userId == null) return;

    try {
      // Cek apakah user sudah terdaftar pada challenge ini
      final existing = await SupabaseService.client
          .from('challenge_participants')
          .select('participant_id')
          .eq('user_id', userId)
          .eq('challenge_id', challengeId)
          .maybeSingle();

      if (existing != null) {
        _participantIds[challengeId] = existing['participant_id'] as String;
        return;
      }

      // Catatan: pastikan challenge_id sesuai UUID pada tabel challenges
      final inserted = await SupabaseService.client
          .from('challenge_participants')
          .insert({
            'user_id': userId,
            'challenge_id': challengeId,
            'tanggal_mulai': _todayDate(),
            'status': 'active',
          })
          .select('participant_id')
          .single();

      _participantIds[challengeId] = inserted['participant_id'] as String;
    } catch (e) {
      debugPrint('Info: Join challenge tersimpan lokal (Supabase skip: $e)');
    }
  }

  // Aksi menyimpan hasil check-in harian ke tabel challenge_checkins
  Future<void> completeChallengeCheckIn({
    required String challengeId,
    required int reps,
    required int calories,
  }) async {
    final hariKe = getCheckInDays(challengeId) + 1;

    _challengeCheckIns[challengeId] = hariKe;
    _challengeTotalReps[challengeId] = getTotalReps(challengeId) + reps;
    _challengeCalories[challengeId] = getTotalCalories(challengeId) + calories;
    _checkedInToday[challengeId] = true;
    notifyListeners();

    final userId = _currentUserId;
    if (userId == null) return;

    try {
      var participantId = _participantIds[challengeId];

      // Jika participant_id belum ada di memori, cari atau buat di challenge_participants
      if (participantId == null) {
        final existing = await SupabaseService.client
            .from('challenge_participants')
            .select('participant_id')
            .eq('user_id', userId)
            .eq('challenge_id', challengeId)
            .maybeSingle();

        if (existing != null) {
          participantId = existing['participant_id'] as String;
        } else {
          final inserted = await SupabaseService.client
              .from('challenge_participants')
              .insert({
                'user_id': userId,
                'challenge_id': challengeId,
                'tanggal_mulai': _todayDate(),
                'status': 'active',
              })
              .select('participant_id')
              .single();
          participantId = inserted['participant_id'] as String;
        }
        _participantIds[challengeId] = participantId;
      }

      await SupabaseService.client.from('challenge_checkins').insert({
        'participant_id': participantId,
        'hari_ke': hariKe,
        'repetisi': reps,
        'kalori_terbakar': calories,
        'tanggal': _todayDate(),
      });
    } catch (e) {
      debugPrint('Info: Check-in tersimpan lokal (Supabase skip: $e)');
    }
  }

  // Aksi menyelesaikan workout, menambah streak, dan menyimpan ke tabel workout_logs
  Future<void> completeWorkout({
    required String workoutId,
    required int calories,
    required int durationMinutes,
    int repetisi = 0,
  }) async {
    _streakCount += 1;
    // Tandai hari terakhir sebagai aktif
    _weeklyActiveDays[_weeklyActiveDays.length - 1] = true;
    notifyListeners();

    final userId = _currentUserId;
    if (userId == null) return;

    try {
      // Catatan: pastikan workout_id sesuai UUID pada tabel workouts
      await SupabaseService.client.from('workout_logs').insert({
        'user_id': userId,
        'workout_id': workoutId,
        'tanggal': _todayDate(),
        'repetisi': repetisi,
        'durasi_menit': durationMinutes,
        'kalori_terbakar': calories,
      });
    } catch (e) {
      debugPrint('Info: Workout selesai lokal (Supabase skip: $e)');
    }
  }
}
