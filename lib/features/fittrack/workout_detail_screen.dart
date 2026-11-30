import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/fittrack_models.dart';
import '../../providers/fittrack_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';
import 'day_streak_screen.dart';

// Halaman detail program workout beserta pengaturan peralatan & daftar latihan
class WorkoutDetailScreen extends StatefulWidget {
  final WorkoutProgram workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  // State lokal untuk pengaturan pemanasan dan alat latihan
  bool _startWithWarmup = true;
  final Map<String, bool> _selectedTools = {
    'Dumbbell': true,
    'Barbell': false,
    'Pull Up Bar': false,
    'Resistance Band': false,
    'Chair': false,
  };

  // Mengambil teks alat latihan yang aktif saat ini
  String get _activeToolsLabel {
    final active = _selectedTools.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    if (active.isEmpty) return 'None';
    if (active.length == 1) return active.first;
    return '${active.first} +${active.length - 1}';
  }

  // Menghitung total kalori dan durasi berdasarkan opsi pemanasan
  int get _totalCalories =>
      widget.workout.calories + (_startWithWarmup ? 14 : 0);
  int get _totalMinutes =>
      widget.workout.durationMinutes + (_startWithWarmup ? 3 : 0);

  @override
  Widget build(BuildContext context) {
    // Mengambil tema warna dan tipografi Material 3
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    // Menggabungkan daftar latihan pemanasan (jika aktif) dan latihan inti
    final List<ExerciseItem> exercises = [
      if (_startWithWarmup) ...widget.workout.warmupExercises,
      ...widget.workout.mainExercises,
    ];

    return Scaffold(
      backgroundColor: colors.surface,
      body: Stack(
        children: [
          const AmbientGlow(),

          // Konten detail workout yang dapat digulir
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dengan gambar dan statistik kalori/waktu
                _buildHeader(context),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kartu pengaturan Duration, Fitness Tools, Warmup
                      _buildSettingsCard(),

                      const SizedBox(height: 24),

                      Text(
                        'Exercise List',
                        style: textTheme.titleLarge,
                      ),

                      const SizedBox(height: 16),

                      // Daftar gerakan dan jeda istirahat
                      ...exercises.map((item) {
                        if (item.isRest) {
                          return _buildRestDivider(item.durationSeconds);
                        }
                        return _buildExerciseRow(item);
                      }),

                      // Jarak bawah agar tidak tertutup tombol Start
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tombol Start melayang di bagian bawah layar
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: ElevatedButton(
              onPressed: () async {
                // Simpan penyelesaian latihan melalui Provider (sinkron ke workout_logs)
                final exerciseCount = exercises.where((e) => !e.isRest).length;
                await context.read<FitTrackProvider>().completeWorkout(
                      workoutId: widget.workout.id,
                      calories: _totalCalories,
                      durationMinutes: _totalMinutes,
                      repetisi: exerciseCount,
                    );

                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkoutCompletedScreen(
                      workout: widget.workout,
                      calories: _totalCalories,
                      minutes: _totalMinutes,
                      exercises: exercises,
                    ),
                  ),
                );
              },
              child: const Text('Start'),
            ),
          ),
        ],
      ),
    );
  }

  // Header atas berisi tombol back, judul workout, deskripsi, kalori, dan menit
  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            widget.workout.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: AppTheme.surfaceCard),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.4),
                  Colors.black.withValues(alpha: 0.8),
                  AppTheme.backgroundBlack,
                ],
              ),
            ),
          ),
          const Positioned(
            top: 48,
            left: 20,
            child: BackCircleButton(),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Column(
              children: [
                Text(
                  widget.workout.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.workout.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_fire_department_outlined,
                      color: AppTheme.calorieOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$_totalCalories calories',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    const SizedBox(width: 24),
                    const Icon(
                      Icons.access_time,
                      color: AppTheme.durationBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$_totalMinutes minutes',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Kartu pengaturan Duration, Fitness Tools, dan Switch pemanasan
  Widget _buildSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.timer_outlined, color: Colors.white),
            title: const Text(
              'Duration',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            trailing: Text(
              '${widget.workout.durationMinutes} min',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          ListTile(
            leading: const Icon(Icons.fitness_center, color: Colors.white),
            title: const Text(
              'Fitness Tools',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            trailing: Text(
              _activeToolsLabel,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            onTap: _showFitnessToolsSheet,
          ),
          const Divider(height: 1, color: Colors.white12),
          ListTile(
            leading: const Icon(Icons.accessibility_new, color: Colors.white),
            title: const Text(
              'Start with a warmup',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            trailing: Switch(
              value: _startWithWarmup,
              onChanged: (value) {
                setState(() => _startWithWarmup = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan modal bottom sheet putih untuk memilih peralatan fitness
  void _showFitnessToolsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fitness Tools',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Daftar switch alat olahraga
                  ..._selectedTools.keys.map((toolName) {
                    final isSelected = _selectedTools[toolName] ?? false;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.fitness_center,
                            color: Colors.black87,
                            size: 22,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              toolName,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: isSelected,
                            onChanged: (val) {
                              // Perbarui state modal dan state halaman detail
                              setModalState(() {
                                _selectedTools[toolName] = val;
                              });
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Tombol Done berwarna hitam
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Baris item satu gerakan latihan
  Widget _buildExerciseRow(ExerciseItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFD9D9D9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_run,
              color: Colors.black54,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    '${item.durationSeconds} s',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Garis pemisah waktu istirahat (Rest: 30 s)
  Widget _buildRestDivider(int seconds) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Colors.white24)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Rest: $seconds s',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Expanded(child: Divider(color: Colors.white24)),
        ],
      ),
    );
  }
}

// Halaman konfirmasi setelah workout selesai dikerjakan
class WorkoutCompletedScreen extends StatelessWidget {
  final WorkoutProgram workout;
  final int calories;
  final int minutes;
  final List<ExerciseItem> exercises;

  const WorkoutCompletedScreen({
    super.key,
    required this.workout,
    required this.calories,
    required this.minutes,
    required this.exercises,
  });

  @override
  Widget build(BuildContext context) {
    final completedList = exercises.where((e) => !e.isRest).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: Stack(
        children: [
          const AmbientGlow(),

          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Workout Completed
                SizedBox(
                  height: 270,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        workout.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: AppTheme.surfaceCard),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.45),
                              Colors.black.withValues(alpha: 0.85),
                              AppTheme.backgroundBlack,
                            ],
                          ),
                        ),
                      ),
                      const Positioned(
                        top: 48,
                        left: 20,
                        child: BackCircleButton(),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 24,
                        child: Column(
                          children: [
                            Text(
                              workout.title,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Workout Completed!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.local_fire_department_outlined,
                                  color: AppTheme.calorieOrange,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '$calories calories',
                                  style: const TextStyle(color: Colors.white),
                                ),
                                const SizedBox(width: 24),
                                const Icon(
                                  Icons.access_time,
                                  color: AppTheme.durationBlue,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '$minutes minutes',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Review Exercises',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...completedList.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD9D9D9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.durationSeconds} s',
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tombol Continue menuju halaman Day Streak
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const DayStreakScreen()),
                );
              },
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }
}
