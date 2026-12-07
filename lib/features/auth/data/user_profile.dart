
/// Model profil pengguna WellMate.
/// Digunakan untuk onboarding, Home, dan Edit Profile.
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

  // Identitas pengguna.
  String name;
  String email;
  String gender;
  int age;
  DateTime? birthday;

  // Data tubuh.
  int heightCm;
  double weightKg;
  double? goalWeightKg;

  // Data onboarding.
  String goal;
  List<String> focusAreas;
  String activityLevel;
  List<String> motivations;
  List<String> places;
  String commitment;

  /// 0 = Minggu, 1 = Senin, ..., 6 = Sabtu.
  List<int> trainingDays;

  // Lokasi foto profil lokal.
  String? avatarPath;

  /// Nama yang ditampilkan dalam aplikasi.
  String get displayName =>
      name.trim().isEmpty ? 'WellMate' : name;

  /// Target berat untuk statistik.
  double get effectiveGoalWeight {
    if (goalWeightKg != null) {
      return goalWeightKg!;
    }

    return goal == 'Lose weight'
        ? weightKg - 6
        : weightKg + 4;
  }

  /// Program latihan berdasarkan tujuan pengguna.
  String get planName {
    return goal == 'Lose weight'
        ? 'Fat Burner'
        : 'Full Body Gainer';
  }

  /// Tingkat kesulitan berdasarkan aktivitas.
  String get difficulty {
    switch (activityLevel) {
      case 'Not active':
      case 'Lightly active':
        return 'Beginner';

      case 'Highly active':
        return 'Advanced';

      default:
        return 'Intermediate';
    }
  }

  /// Durasi program berdasarkan komitmen.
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

  /// Membuat salinan profil.
  UserProfile copy() {
    return UserProfile.fromJson(toJson());
  }

  /// Format JSON untuk penyimpanan lokal WellMate.
  /// Nama key dipertahankan agar kompatibel
  /// dengan kode Flutter yang sudah ada.
  Map<String, dynamic> toJson() {
    return {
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
  }

  /// Metadata untuk Supabase Auth signUp().
  ///
  /// Nama key disesuaikan dengan function
  /// public.handle_new_user() di Supabase.
  ///
  /// Trigger akan mengisi:
  /// - profiles
  /// - user_profiles
  /// - user_settings
  /// - weight_logs
  Map<String, dynamic> toSignUpMetadata() {
    return {
      'nama': name.trim(),
      'jenis_kelamin': gender,
      'umur': age,
      'tanggal_lahir':
          birthday?.toIso8601String().split('T').first,
      'tinggi_badan_cm': heightCm,
      'berat_badan_kg': weightKg,
      'target_berat_kg': goalWeightKg,
      'tujuan': goal,
      'fokus_area': List<String>.from(focusAreas),
      'tingkat_aktivitas': activityLevel,
      'motivasi': List<String>.from(motivations),
      'tempat_latihan': List<String>.from(places),
      'komitmen': commitment,
      'hari_latihan': List<int>.from(trainingDays),
    };
  }

  /// Membaca data profil dari JSON lokal.
  factory UserProfile.fromJson(Map<String, dynamic> j) {
    List<String> strings(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    List<int> ints(dynamic value) {
      if (value is List) {
        return value
            .map((e) => (e as num).toInt())
            .toList();
      }
      return <int>[];
    }

    final birthdayRaw = j['birthday'];

    return UserProfile(
      name: (j['name'] ?? '') as String,
      email: (j['email'] ?? '') as String,
      gender: (j['gender'] ?? 'Male') as String,
      age: (j['age'] as num?)?.toInt() ?? 20,
      birthday: birthdayRaw is String
          ? DateTime.tryParse(birthdayRaw)
          : null,
      heightCm:
          (j['heightCm'] as num?)?.toInt() ?? 170,
      weightKg:
          (j['weightKg'] as num?)?.toDouble() ?? 65,
      goalWeightKg:
          (j['goalWeightKg'] as num?)?.toDouble(),
      goal: (j['goal'] ?? 'Gain muscle') as String,
      focusAreas: strings(j['focusAreas']),
      activityLevel:
          (j['activityLevel'] ??
              'Moderately active') as String,
      motivations: strings(j['motivations']),
      places: strings(j['places']),
      commitment:
          (j['commitment'] ??
              'At least 3 months') as String,
      trainingDays: j['trainingDays'] == null
          ? null
          : ints(j['trainingDays']),
      avatarPath: j['avatarPath'] as String?,
    );
  }
}
