import 'package:flutter/foundation.dart';

import '../../../core/assets.dart';
import '../../../core/storage/local_store.dart';

class Challenge {
  const Challenge({
    required this.id,
    required this.name,
    required this.description,
    required this.days,
    required this.caloriesPerDay,
    required this.baseTarget,
    required this.unit,
    required this.thumb,
    required this.hero,
    this.caloriesPerRep = 2.5,
  });

  final String id;
  final String name;
  final String description;
  final int days;
  final int caloriesPerDay;

  /// Target hari pertama. Bertambah 1 tiap 2 hari.
  final int baseTarget;

  /// Satuan check-in (Repetisi / Detik).
  final String unit;
  final String thumb;
  final String hero;
  final double caloriesPerRep;

  int targetForDay(int day) => baseTarget + ((day - 1) ~/ 2);
}

class CheckIn {
  CheckIn({required this.day, required this.reps, required this.date});

  final int day;
  final int reps;
  final DateTime date;

  Map<String, dynamic> toJson() =>
      {'day': day, 'reps': reps, 'date': date.toIso8601String()};

  factory CheckIn.fromJson(Map<String, dynamic> j) => CheckIn(
        day: (j['day'] as num?)?.toInt() ?? 1,
        reps: (j['reps'] as num?)?.toInt() ?? 0,
        date: DateTime.tryParse((j['date'] ?? '') as String) ?? DateTime.now(),
      );
}

class ChallengeProgress {
  ChallengeProgress({required this.joinedAt, List<CheckIn>? checkIns})
      : checkIns = checkIns ?? <CheckIn>[];

  final DateTime joinedAt;
  final List<CheckIn> checkIns;

  int get totalReps => checkIns.fold(0, (s, c) => s + c.reps);
  int get nextDay => checkIns.length + 1;

  bool get checkedInToday {
    final now = DateTime.now();
    return checkIns.any((c) =>
        c.date.year == now.year && c.date.month == now.month && c.date.day == now.day);
  }

  Map<String, dynamic> toJson() => {
        'joinedAt': joinedAt.toIso8601String(),
        'checkIns': checkIns.map((c) => c.toJson()).toList(),
      };

  factory ChallengeProgress.fromJson(Map<String, dynamic> j) => ChallengeProgress(
        joinedAt: DateTime.tryParse((j['joinedAt'] ?? '') as String) ?? DateTime.now(),
        checkIns: (j['checkIns'] as List? ?? const [])
            .map((e) => CheckIn.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );
}

/// Challenge yang diikuti dan check-in harian. Disimpan di perangkat.
class ChallengeStore extends ChangeNotifier {
  ChallengeStore(this._store);

  final LocalStore _store;
  String? _userKey;
  final Map<String, ChallengeProgress> _progress = {};

  static const List<Challenge> challenges = [
    Challenge(
      id: 'iron-chair',
      name: 'Iron Chair Challenge',
      description: 'Wall sit challenge that will build strong and enduring legs',
      days: 30,
      caloriesPerDay: 35,
      baseTarget: 30,
      unit: 'Detik',
      thumb: Assets.chair,
      hero: Assets.challengeHeader,
      caloriesPerRep: 0.6,
    ),
    Challenge(
      id: 'push-up-30',
      name: '30 Days Push Up',
      description: 'Ab workout that will get you a shredded six- pack in no time',
      days: 30,
      caloriesPerDay: 40,
      baseTarget: 15,
      unit: 'Repetisi',
      thumb: Assets.catChallenge,
      hero: Assets.pushupHero,
    ),
  ];

  static Challenge byId(String id) =>
      challenges.firstWhere((c) => c.id == id, orElse: () => challenges.last);

  String get _key => 'wm.challenges.${_userKey ?? 'guest'}';

  void bindUser(String? email) {
    _userKey = email;
    _progress.clear();
    if (email != null) {
      final data = _store.readMap(_key) ?? {};
      data.forEach((id, value) {
        if (value is Map) {
          _progress[id] = ChallengeProgress.fromJson(value.cast<String, dynamic>());
        }
      });
    }
    notifyListeners();
  }

  ChallengeProgress? progressOf(String id) => _progress[id];
  bool isJoined(String id) => _progress.containsKey(id);

  Future<void> join(String id) async {
    _progress.putIfAbsent(id, () => ChallengeProgress(joinedAt: DateTime.now()));
    await _save();
    notifyListeners();
  }

  Future<void> checkIn(String id, int reps) async {
    final p = _progress.putIfAbsent(id, () => ChallengeProgress(joinedAt: DateTime.now()));
    p.checkIns.add(CheckIn(day: p.nextDay, reps: reps, date: DateTime.now()));
    await _save();
    notifyListeners();
  }

  Future<void> _save() {
    if (_userKey == null) return Future.value();
    final map = <String, dynamic>{};
    _progress.forEach((k, v) => map[k] = v.toJson());
    return _store.writeMap(_key, map);
  }
}
