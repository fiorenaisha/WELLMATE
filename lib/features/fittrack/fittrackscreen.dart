import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/fittrack_models.dart';
import '../../providers/fittrack_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';
import '../nutrifit/nutrifit_screen.dart';
import 'challenge_category_screen.dart';
import 'day_streak_screen.dart';
import 'workout_category_screen.dart';
import 'workout_detail_screen.dart';

// Halaman utama dashboard Fit Track
class FitTrackScreen extends StatelessWidget {
  const FitTrackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      extendBody: true,

      // Bar navigasi bawah dengan FitTrack sebagai tombol aktif
      bottomNavigationBar: WellMateBottomNav(
        activeTab: 2,
        onHomeTap: () {},
        onTrackerTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DayStreakScreen()),
          );
        },
        onFitTrackTap: () {},
        onNutriFitTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const NutriFitScreen()),
          );
        },
        onProfileTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DayStreakScreen()),
          );
        },
      ),

      body: Stack(
        children: [
          const AmbientGlow(),

          // Konten halaman yang dapat digulir
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Judul utama menggunakan Typography Material 3
                  Text(
                    'Fit Track',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Kategori 1: Strength
                  _buildCategoryCard(
                    context: context,
                    title: 'Strength',
                    imageUrl:
                        'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=400&q=80',
                    fallbackIcon: Icons.fitness_center,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WorkoutCategoryScreen(
                            categoryTitle: 'Strength',
                            subtitle:
                                'Improve strength and endurance. Choose a muscle group you want to target and see result shortly!',
                            heroImageUrl:
                                'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=600&q=80',
                          ),
                        ),
                      );
                    },
                  ),

                  // Kategori 2: Cardio
                  _buildCategoryCard(
                    context: context,
                    title: 'Cardio',
                    imageUrl:
                        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=400&q=80',
                    fallbackIcon: Icons.directions_run,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WorkoutCategoryScreen(
                            categoryTitle: 'Cardio',
                            subtitle:
                                'Boost heart health and burn calories fast with dynamic cardio workouts!',
                            heroImageUrl:
                                'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=600&q=80',
                          ),
                        ),
                      );
                    },
                  ),

                  // Kategori 3: Challenge
                  _buildCategoryCard(
                    context: context,
                    title: 'Challenge',
                    imageUrl:
                        'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=400&q=80',
                    fallbackIcon: Icons.sports_gymnastics,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChallengeCategoryScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Bagian grafik berat badan (ketuk untuk mencatat ke weight_logs)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Weight',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showWeightDialog(context),
                        child: Consumer<FitTrackProvider>(
                          builder: (_, provider, _) => Row(
                            children: [
                              Text(
                                '${provider.latestWeight.toStringAsFixed(1)} kg',
                                style: const TextStyle(
                                  color: AppTheme.primaryGold,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.add_circle_outline,
                                color: AppTheme.primaryGold,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  GestureDetector(
                    onTap: () => _showWeightDialog(context),
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Consumer<FitTrackProvider>(
                        builder: (_, provider, _) => CustomPaint(
                          painter: WeightChartPainter(
                            weights: provider.weightEntries,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Bagian daftar program workouts
                  Text(
                    'Workouts',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Menampilkan beberapa program latihan populer
                  ...FitTrackData.workouts.take(3).map(
                    (workout) => _buildWorkoutCard(
                      context: context,
                      workout: workout,
                    ),
                  ),

                  // Jarak bawah agar tidak tertutup navigasi
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Membuat kartu kategori dengan teks di kiri dan gambar di kanan
  Widget _buildCategoryCard({
    required BuildContext context,
    required String title,
    required String imageUrl,
    required IconData fallbackIcon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Teks kategori di sebelah kiri
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Gambar atlet di sebelah kanan
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 150,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(
                        fallbackIcon,
                        color: AppTheme.primaryGold,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Membuat baris program workout menggunakan ListTile
  Widget _buildWorkoutCard({
    required BuildContext context,
    required WorkoutProgram workout,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF242426),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.fitness_center,
            color: AppTheme.primaryGold,
            size: 24,
          ),
        ),
        title: Text(
          workout.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          '${workout.category} • ${workout.durationMinutes} Min',
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white38,
          size: 14,
        ),
        onTap: () {
          // Navigasi ke halaman detail workout sambil mengirim data workout
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorkoutDetailScreen(workout: workout),
            ),
          );
        },
      ),
    );
  }

  // Menampilkan dialog input berat badan baru (kg)
  void _showWeightDialog(BuildContext context) {
    final provider = context.read<FitTrackProvider>();
    final controller = TextEditingController(
      text: provider.latestWeight.toStringAsFixed(1),
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceCard,
        title: const Text(
          'Catat Berat Badan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Contoh: 62.5',
            hintStyle: TextStyle(color: Colors.white38),
            suffixText: 'kg',
            suffixStyle: TextStyle(color: AppTheme.primaryGold),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () async {
              final raw = controller.text.replaceAll(',', '.').trim();
              final value = double.tryParse(raw);
              if (value != null && value > 0) {
                await provider.addWeightLog(value);
              }
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text(
              'Simpan',
              style: TextStyle(
                color: AppTheme.primaryGold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }
}

// Menggambar grafik kurva emas dan titik data berdasarkan daftar berat badan
class WeightChartPainter extends CustomPainter {
  final List<double> weights;

  WeightChartPainter({required this.weights});

  @override
  void paint(Canvas canvas, Size size) {
    if (weights.isEmpty) return;

    // Mencari nilai minimum dan maksimum agar kurva proporsional di dalam kotak
    var minWeight = weights.first;
    var maxWeight = weights.first;
    for (final w in weights) {
      if (w < minWeight) minWeight = w;
      if (w > maxWeight) maxWeight = w;
    }
    final range = (maxWeight - minWeight) < 1.0 ? 1.0 : (maxWeight - minWeight);

    // Menghitung koordinat titik untuk setiap data berat badan
    final points = <Offset>[];
    final count = weights.length;
    for (var i = 0; i < count; i++) {
      final x = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
      final normalized = (weights[i] - minWeight) / range;
      final y = size.height * (0.82 - normalized * 0.64);
      points.add(Offset(x, y));
    }

    // 1. Menggambar jalur kurva lengkung melewati semua titik
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final midX = (points[i].dx + points[i + 1].dx) / 2;
      final midY = (points[i].dy + points[i + 1].dy) / 2;
      path.quadraticBezierTo(points[i].dx, points[i].dy, midX, midY);
    }
    if (points.length > 1) {
      path.lineTo(points.last.dx, points.last.dy);
    }

    // 2. Mengisi warna gradasi di bawah kurva
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primaryGold.withValues(alpha: 0.45),
          AppTheme.primaryGold.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 3. Menggambar garis kurva utama
    final linePaint = Paint()
      ..color = AppTheme.primaryGold
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, linePaint);

    // 4. Menggambar titik data
    final dotPaint = Paint()
      ..color = const Color(0xFFFFF2B2)
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant WeightChartPainter oldDelegate) {
    return oldDelegate.weights != weights;
  }
}
