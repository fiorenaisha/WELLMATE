/// Profil pengguna. Diisi dari onboarding, bisa diubah di Edit Profile.
class UserProfile {
  UserProfile({
    this.name = '',
    this.email = '',
    this.gender = 'Male',
    this.age = 20,
    this.birthday,
    this.heightCm = 170,
    this.weightKg = 65,
    this.goalWeightKg,
    this.goal = 'Gain muscle',
    List<String>? focusAreas,
    this.activityLevel = 'Moderately active',
    List<String>? motivations,
    List<String>? places,
    this.commitment = 'At least 3 months',
    List<int>? trainingDays,
    this.avatarPath,
  })  : focusAreas = focusAreas ?? <String>[],
        motivations = motivations ?? <String>[],
        places = places ?? <String>[],
        trainingDays = trainingDays ?? <int>[0, 2, 4, 5];

  String name;
  String email;
  String gender;
  int age;
  DateTime? birthday;
  int heightCm;
  double weightKg;
  double? goalWeightKg;
  String goal;
  List<String> focusAreas;
  String activityLevel;
  List<String> motivations;
  List<String> places;
  String commitment;

  /// Hari latihan: 0 = Minggu ... 6 = Sabtu.
  List<int> trainingDays;
  String? avatarPath;

  String get displayName => name.isEmpty ? 'WellMate' : name;

  /// Target berat (Stats "Goals"). Jika belum diatur: -6 kg untuk
  /// "Lose weight", +4 kg untuk "Gain muscle".
  double get effectiveGoalWeight {
    if (goalWeightKg != null) return goalWeightKg!;
    return goal == 'Lose weight' ? weightKg - 6 : weightKg + 4;
  }

  /// Nama program hasil onboarding (layar "Your plan is ready!").
  String get planName => goal == 'Lose weight' ? 'Fat Burner' : 'Full Body Gainer';

  String get difficulty {
    switch (activityLevel) {
      case 'Not active':
        return 'Beginner';
      case 'Lightly active':
        return 'Beginner';
      case 'Highly active':
        return 'Advanced';
      default:
        return 'Intermediate';
    }
  }

  String get planDuration {
    switch (commitment) {
      case 'At least a year':
        return '24 weeks';
      case 'At least a month':
        return '4 weeks';
      default:
        return '12 weeks';
    }
  }

  UserProfile copy() => UserProfile.fromJson(toJson());

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'gender': gender,
        'age': age,
        'birthday': birthday?.toIso8601String(),
        'heightCm': heightCm,
        'weightKg': weightKg,
        'goalWeightKg': goalWeightKg,
        'goal': goal,
        'focusAreas': focusAreas,
        'activityLevel': activityLevel,
        'motivations': motivations,
        'places': places,
        'commitment': commitment,
        'trainingDays': trainingDays,
        'avatarPath': avatarPath,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    List<String> strings(dynamic v) =>
        v is List ? v.map((e) => e.toString()).toList() : <String>[];
    List<int> ints(dynamic v) =>
        v is List ? v.map((e) => (e as num).toInt()).toList() : <int>[];
    final birthdayRaw = j['birthday'];
    return UserProfile(
      name: (j['name'] ?? '') as String,
      email: (j['email'] ?? '') as String,
      gender: (j['gender'] ?? 'Male') as String,
      age: (j['age'] as num?)?.toInt() ?? 20,
      birthday: birthdayRaw is String ? DateTime.tryParse(birthdayRaw) : null,
      heightCm: (j['heightCm'] as num?)?.toInt() ?? 170,
      weightKg: (j['weightKg'] as num?)?.toDouble() ?? 65,
      goalWeightKg: (j['goalWeightKg'] as num?)?.toDouble(),
      goal: (j['goal'] ?? 'Gain muscle') as String,
      focusAreas: strings(j['focusAreas']),
      activityLevel: (j['activityLevel'] ?? 'Moderately active') as String,
      motivations: strings(j['motivations']),
      places: strings(j['places']),
      commitment: (j['commitment'] ?? 'At least 3 months') as String,
      trainingDays: j['trainingDays'] == null ? null : ints(j['trainingDays']),
      avatarPath: j['avatarPath'] as String?,
    );
  }
}
