import 'package:flutter/foundation.dart';

import '../../../core/storage/local_store.dart';
import 'workout_catalog.dart';

class WorkoutLog {
  WorkoutLog({
    required this.date,
    required this.programId,
    required this.programName,
    required this.calories,
    required this.minutes,
    required this.exercises,
  });

  final DateTime date;
  final String programId;
  final String programName;
  final int calories;
  final int minutes;
  final int exercises;

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'programId': programId,
        'programName': programName,
        'calories': calories,
        'minutes': minutes,
        'exercises': exercises,
      };

  factory WorkoutLog.fromJson(Map<String, dynamic> j) => WorkoutLog(
        date: DateTime.tryParse((j['date'] ?? '') as String) ?? DateTime.now(),
        programId: (j['programId'] ?? '') as String,
        programName: (j['programName'] ?? '') as String,
        calories: (j['calories'] as num?)?.toInt() ?? 0,
        minutes: (j['minutes'] as num?)?.toInt() ?? 0,
        exercises: (j['exercises'] as num?)?.toInt() ?? 0,
      );
}

class WeightLog {
  WeightLog(this.date, this.kg);

  final DateTime date;
  final double kg;

  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'kg': kg};

  factory WeightLog.fromJson(Map<String, dynamic> j) => WeightLog(
        DateTime.tryParse((j['date'] ?? '') as String) ?? DateTime.now(),
        (j['kg'] as num?)?.toDouble() ?? 0,
      );
}

class ReminderSettings {
  ReminderSettings({this.enabled = true, List<int>? days, this.hour = 9, this.minute = 0})
      : days = days ?? <int>[0, 2, 4, 5];

  bool enabled;

  /// 0 = Minggu ... 6 = Sabtu.
  List<int> days;
  int hour;
  int minute;

  Map<String, dynamic> toJson() =>
      {'enabled': enabled, 'days': days, 'hour': hour, 'minute': minute};

  factory ReminderSettings.fromJson(Map<String, dynamic>? j) {
    if (j == null) return ReminderSettings();
    return ReminderSettings(
      enabled: (j['enabled'] ?? true) as bool,
      days: (j['days'] as List?)?.map((e) => (e as num).toInt()).toList(),
      hour: (j['hour'] as num?)?.toInt() ?? 9,
      minute: (j['minute'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Riwayat latihan, berat badan, streak, dan pengaturan latihan per pengguna.
/// Disimpan di perangkat.
class ActivityStore extends ChangeNotifier {
  ActivityStore(this._store);

  final LocalStore _store;
  String? _userKey;

  final List<WorkoutLog> _logs = [];
  final List<WeightLog> _weights = [];
  List<String> _packs = List<String>.from(WorkoutCatalog.equipment);
  ReminderSettings _reminders = ReminderSettings();
  bool _exerciseSound = true;
  bool _welcomeSound = true;

  List<WorkoutLog> get logs => List.unmodifiable(_logs);
  List<WeightLog> get weights => List.unmodifiable(_weights);
  List<String> get packs => List.unmodifiable(_packs);
  ReminderSettings get reminders => _reminders;
  bool get exerciseSound => _exerciseSound;
  bool get welcomeSound => _welcomeSound;

  String get _key => 'wm.activity.${_userKey ?? 'guest'}';

  /// Dipanggil saat pengguna login/logout.
  void bindUser(String? email, {double? initialWeight}) {
    _userKey = email;
    _logs.clear();
    _weights.clear();
    _packs = List<String>.from(WorkoutCatalog.equipment);
    _reminders = ReminderSettings();
    _exerciseSound = true;
    _welcomeSound = true;
    if (email == null) {
      notifyListeners();
      return;
    }
    final data = _store.readMap(_key);
    if (data != null) {
      for (final e in (data['logs'] as List? ?? const [])) {
        _logs.add(WorkoutLog.fromJson((e as Map).cast<String, dynamic>()));
      }
      for (final e in (data['weights'] as List? ?? const [])) {
        _weights.add(WeightLog.fromJson((e as Map).cast<String, dynamic>()));
      }
      final packs = data['packs'];
      if (packs is List) _packs = packs.map((e) => e.toString()).toList();
      _reminders = ReminderSettings.fromJson(
        (data['reminders'] as Map?)?.cast<String, dynamic>(),
      );
      _exerciseSound = (data['exerciseSound'] ?? true) as bool;
      _welcomeSound = (data['welcomeSound'] ?? true) as bool;
    }
    if (_weights.isEmpty && initialWeight != null) {
      _weights.add(WeightLog(DateTime.now(), initialWeight));
      _save();
    }
    notifyListeners();
  }

  Future<void> _save() {
    if (_userKey == null) return Future.value();
    return _store.writeMap(_key, {
      'logs': _logs.map((e) => e.toJson()).toList(),
      'weights': _weights.map((e) => e.toJson()).toList(),
      'packs': _packs,
      'reminders': _reminders.toJson(),
      'exerciseSound': _exerciseSound,
      'welcomeSound': _welcomeSound,
    });
  }

  // ---------------- Latihan ----------------

  Future<void> addWorkout(WorkoutLog log) async {
    _logs.add(log);
    await _save();
    notifyListeners();
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  Set<DateTime> get _workoutDays => _logs.map((l) => _day(l.date)).toSet();

  bool didWorkoutOn(DateTime day) => _workoutDays.contains(_day(day));

  /// Hari berturut-turut dengan latihan, berakhir hari ini atau kemarin.
  int get currentStreak {
    final days = _workoutDays;
    var cursor = _day(DateTime.now());
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    final days = _workoutDays.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? prev;
    for (final d in days) {
      if (prev != null && d.difference(prev).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  DateTime get _startOfWeek {
    final today = _day(DateTime.now());
    // DateTime.weekday: Senin = 1 ... Minggu = 7. Minggu dianggap awal pekan.
    return today.subtract(Duration(days: today.weekday % 7));
  }

  List<WorkoutLog> get thisWeek =>
      _logs.where((l) => !l.date.isBefore(_startOfWeek)).toList();

  int get workoutsThisWeek => thisWeek.length;

  int get caloriesToday => _logs
      .where((l) => _day(l.date) == _day(DateTime.now()))
      .fold(0, (sum, l) => sum + l.calories);

  int get totalCalories => _logs.fold(0, (sum, l) => sum + l.calories);
  int get totalMinutes => _logs.fold(0, (sum, l) => sum + l.minutes);
  int get totalWorkouts => _logs.length;

  /// Menit latihan 7 hari terakhir (untuk grafik Stats > Workout).
  List<int> get last7DaysMinutes {
    final today = _day(DateTime.now());
    return List<int>.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return _logs
          .where((l) => _day(l.date) == day)
          .fold(0, (sum, l) => sum + l.minutes);
    });
  }

  // ---------------- Berat badan ----------------

  Future<void> addWeight(double kg) async {
    final today = _day(DateTime.now());
    _weights.removeWhere((w) => _day(w.date) == today);
    _weights.add(WeightLog(DateTime.now(), kg));
    _weights.sort((a, b) => a.date.compareTo(b.date));
    await _save();
    notifyListeners();
  }

  double? get currentWeight => _weights.isEmpty ? null : _weights.last.kg;
  double? get startWeight => _weights.isEmpty ? null : _weights.first.kg;

  // ---------------- Exercise Packs ----------------

  Future<void> removePack(String name) async {
    _packs.remove(name);
    await _save();
    notifyListeners();
  }

  Future<void> addPack(String name) async {
    if (_packs.contains(name)) return;
    _packs.add(name);
    _packs.sort((a, b) => WorkoutCatalog.equipment
        .indexOf(a)
        .compareTo(WorkoutCatalog.equipment.indexOf(b)));
    await _save();
    notifyListeners();
  }

  // ---------------- Reminders & Sound ----------------

  Future<void> updateReminders(void Function(ReminderSettings r) change) async {
    change(_reminders);
    await _save();
    notifyListeners();
  }

  Future<void> setExerciseSound(bool value) async {
    _exerciseSound = value;
    await _save();
    notifyListeners();
  }

  Future<void> setWelcomeSound(bool value) async {
    _welcomeSound = value;
    await _save();
    notifyListeners();
  }
}
