// Model untuk satu gerakan latihan di dalam program workout
class ExerciseItem {
  final String name;
  final int durationSeconds;
  final bool isRest;

  const ExerciseItem({
    required this.name,
    this.durationSeconds = 30,
    this.isRest = false,
  });
}

// Model untuk program workout (misalnya Insane Six Pack, Full Body, dll)
class WorkoutProgram {
  final String id;
  final String title;
  final String category; // Strength atau Cardio
  final String group; // Full Body, Abs & Core, Lower Body, Upper Body
  final String description;
  final int calories;
  final int durationMinutes;
  final String imageUrl;
  final List<ExerciseItem> warmupExercises;
  final List<ExerciseItem> mainExercises;

  const WorkoutProgram({
    required this.id,
    required this.title,
    required this.category,
    required this.group,
    required this.description,
    required this.calories,
    required this.durationMinutes,
    required this.imageUrl,
    required this.warmupExercises,
    required this.mainExercises,
  });
}

// Model untuk tantangan harian (misalnya 30 Days Push Up, Iron Chair Challenge)
class ChallengeProgram {
  final String id;
  final String title;
  final String description;
  final int caloriesPerDay;
  final int totalDays;
  final int targetRepsPerDay;
  final String imageUrl;

  const ChallengeProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.caloriesPerDay,
    required this.totalDays,
    required this.targetRepsPerDay,
    required this.imageUrl,
  });
}

// Data dummy awal sesuai desain UI/UX FitTrack
class FitTrackData {
  static const List<ExerciseItem> defaultWarmup = [
    ExerciseItem(name: 'Backward Arm Circles', durationSeconds: 25),
    ExerciseItem(name: 'Sumo Squats', durationSeconds: 30),
    ExerciseItem(name: 'Inchworm', durationSeconds: 30),
    ExerciseItem(name: 'March & Clap', durationSeconds: 30),
    ExerciseItem(name: 'Rest', durationSeconds: 30, isRest: true),
  ];

  static const List<ExerciseItem> insaneSixPackExercises = [
    ExerciseItem(name: 'Single Leg Circles', durationSeconds: 30),
    ExerciseItem(name: 'Teaser', durationSeconds: 30),
    ExerciseItem(name: 'Ab Rollups', durationSeconds: 30),
    ExerciseItem(name: 'Easy Side Plank Raises', durationSeconds: 30),
    ExerciseItem(name: 'Rest', durationSeconds: 30, isRest: true),
    ExerciseItem(name: 'Elevated Crunches', durationSeconds: 30),
    ExerciseItem(name: 'Heel Touches', durationSeconds: 30),
    ExerciseItem(name: 'Reaching Crunch', durationSeconds: 30),
    ExerciseItem(name: 'Side Plank', durationSeconds: 30),
    ExerciseItem(name: 'Rest', durationSeconds: 30, isRest: true),
    ExerciseItem(name: 'Single Leg Plank', durationSeconds: 30),
    ExerciseItem(name: 'Mason Twist', durationSeconds: 30),
    ExerciseItem(name: 'Plank', durationSeconds: 30),
    ExerciseItem(name: 'The Hundred', durationSeconds: 30),
  ];

  static const List<ExerciseItem> generalExercises = [
    ExerciseItem(name: 'Jumping Jacks', durationSeconds: 30),
    ExerciseItem(name: 'Bodyweight Squats', durationSeconds: 30),
    ExerciseItem(name: 'Push Ups', durationSeconds: 30),
    ExerciseItem(name: 'Rest', durationSeconds: 30, isRest: true),
    ExerciseItem(name: 'Lunges', durationSeconds: 30),
    ExerciseItem(name: 'Mountain Climbers', durationSeconds: 30),
    ExerciseItem(name: 'Plank Hold', durationSeconds: 30),
  ];

  static const String _strengthImg =
      'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=500&q=80';
  static const String _absImg =
      'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=500&q=80';
  static const String _cardioImg =
      'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=500&q=80';

  static const List<WorkoutProgram> workouts = [
    WorkoutProgram(
      id: 'full_body',
      title: 'Full Body',
      category: 'Strength',
      group: 'Featured',
      description: 'Complete full body strength routine to build lean muscle.',
      calories: 140,
      durationMinutes: 15,
      imageUrl: _strengthImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'insane_six_pack',
      title: 'Insane Six Pack',
      category: 'Strength',
      group: 'Abs & Core',
      description: 'Ab workout that will get you a shredded six-pack in no time',
      calories: 95,
      durationMinutes: 10,
      imageUrl: _absImg,
      warmupExercises: defaultWarmup,
      mainExercises: insaneSixPackExercises,
    ),
    WorkoutProgram(
      id: 'complex_core',
      title: 'Complex Core',
      category: 'Strength',
      group: 'Abs & Core',
      description: 'Core stability workout for stronger posture and abs.',
      calories: 110,
      durationMinutes: 12,
      imageUrl: _absImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'strong_back',
      title: 'Strong Back',
      category: 'Strength',
      group: 'Abs & Core',
      description: 'Strengthen your upper and lower back muscles safely.',
      calories: 120,
      durationMinutes: 14,
      imageUrl: _strengthImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'complex_lower_body',
      title: 'Complex Lower Body',
      category: 'Strength',
      group: 'Lower Body',
      description: 'Leg and glute focused training for explosive power.',
      calories: 160,
      durationMinutes: 18,
      imageUrl: _strengthImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'explosive_power_jumps',
      title: 'Explosive Power Jumps',
      category: 'Strength',
      group: 'Lower Body',
      description: 'Plyometric jumps to boost lower body strength.',
      calories: 150,
      durationMinutes: 15,
      imageUrl: _cardioImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'amazing_butt',
      title: 'Amazing Butt',
      category: 'Strength',
      group: 'Lower Body',
      description: 'Targeted glute workout to tone and strengthen.',
      calories: 130,
      durationMinutes: 14,
      imageUrl: _absImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'complex_upper_body',
      title: 'Complex Upper Body',
      category: 'Strength',
      group: 'Upper Body',
      description: 'Upper body strength session for chest, back, and arms.',
      calories: 145,
      durationMinutes: 16,
      imageUrl: _strengthImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'chest_arms',
      title: 'Chest & Arms',
      category: 'Strength',
      group: 'Upper Body',
      description: 'Sculpt your chest, biceps, and triceps.',
      calories: 135,
      durationMinutes: 15,
      imageUrl: _strengthImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'shoulders_upper_back',
      title: 'Shoulders & Upper Back',
      category: 'Strength',
      group: 'Upper Body',
      description: 'Build broad shoulders and upper back endurance.',
      calories: 125,
      durationMinutes: 14,
      imageUrl: _strengthImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    // Kategori Cardio
    WorkoutProgram(
      id: 'hiit_fat_burn',
      title: 'HIIT Fat Burn',
      category: 'Cardio',
      group: 'Featured',
      description: 'High intensity cardio session to burn calories fast.',
      calories: 210,
      durationMinutes: 15,
      imageUrl: _cardioImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
    WorkoutProgram(
      id: 'endurance_cardio',
      title: 'Endurance Cardio',
      category: 'Cardio',
      group: 'Cardio Session',
      description: 'Improve stamina and cardiovascular health.',
      calories: 180,
      durationMinutes: 20,
      imageUrl: _cardioImg,
      warmupExercises: defaultWarmup,
      mainExercises: generalExercises,
    ),
  ];

  static const List<ChallengeProgram> challenges = [
    ChallengeProgram(
      id: 'iron_chair',
      title: 'Iron Chair Challenge',
      description: 'Short daily wall sit and chair endurance challenge.',
      caloriesPerDay: 35,
      totalDays: 30,
      targetRepsPerDay: 12,
      imageUrl:
          'https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=400&q=80',
    ),
    ChallengeProgram(
      id: '30_days_pushup',
      title: '30 Days Push Up',
      description:
          'Ab workout that will get you a shredded six-pack in no time',
      caloriesPerDay: 40,
      totalDays: 30,
      targetRepsPerDay: 15,
      imageUrl:
          'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=500&q=80',
    ),
  ];
}
