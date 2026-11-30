import 'package:flutter/material.dart';
import '../../models/fittrack_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';
import 'workout_detail_screen.dart';

// Halaman daftar program workout berdasarkan kategori (Strength atau Cardio)
class WorkoutCategoryScreen extends StatelessWidget {
  final String categoryTitle;
  final String subtitle;
  final String heroImageUrl;

  const WorkoutCategoryScreen({
    super.key,
    required this.categoryTitle,
    required this.subtitle,
    required this.heroImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Menyaring daftar workout sesuai kategori
    final categoryWorkouts = FitTrackData.workouts
        .where((w) => w.category == categoryTitle)
        .toList();

    // Mengelompokkan workout sesuai section di desain
    final featured =
        categoryWorkouts.where((w) => w.group == 'Featured').toList();
    final absAndCore =
        categoryWorkouts.where((w) => w.group == 'Abs & Core').toList();
    final lowerBody =
        categoryWorkouts.where((w) => w.group == 'Lower Body').toList();
    final upperBody =
        categoryWorkouts.where((w) => w.group == 'Upper Body').toList();
    final otherWorkouts = categoryWorkouts
        .where(
          (w) =>
              w.group != 'Featured' &&
              w.group != 'Abs & Core' &&
              w.group != 'Lower Body' &&
              w.group != 'Upper Body',
        )
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: Stack(
        children: [
          const AmbientGlow(),

          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dengan foto latar belakang dan tombol kembali
                _buildHeroHeader(context),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kartu unggulan (misalnya Full Body)
                      ...featured.map((w) => _buildWorkoutTile(context, w)),

                      if (absAndCore.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSectionTitle('Abs & Core'),
                        const SizedBox(height: 12),
                        ...absAndCore.map((w) => _buildWorkoutTile(context, w)),
                      ],

                      // Kartu tips horizontal sesuai desain UI/UX
                      if (categoryTitle == 'Strength') ...[
                        const SizedBox(height: 12),
                        _buildTipBannerCarousel(),
                        const SizedBox(height: 20),
                      ],

                      if (lowerBody.isNotEmpty) ...[
                        _buildSectionTitle('Lower Body'),
                        const SizedBox(height: 12),
                        ...lowerBody.map((w) => _buildWorkoutTile(context, w)),
                        const SizedBox(height: 16),
                      ],

                      if (upperBody.isNotEmpty) ...[
                        _buildSectionTitle('Upper Body'),
                        const SizedBox(height: 12),
                        ...upperBody.map((w) => _buildWorkoutTile(context, w)),
                      ],

                      if (otherWorkouts.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSectionTitle('Recommended'),
                        const SizedBox(height: 12),
                        ...otherWorkouts
                            .map((w) => _buildWorkoutTile(context, w)),
                      ],

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Membuat header bagian atas beserta gambar atlet dan deskripsi
  Widget _buildHeroHeader(BuildContext context) {
    return SizedBox(
      height: 250,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            heroImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: AppTheme.surfaceCard),
          ),
          // Gradasi gelap agar teks tetap terbaca jelas
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.85),
                  AppTheme.backgroundBlack,
                ],
              ),
            ),
          ),
          // Tombol kembali di pojok kiri atas
          const Positioned(
            top: 48,
            left: 20,
            child: BackCircleButton(),
          ),
          // Judul dan subjudul kategori
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Kartu daftar workout dengan gambar di kiri dan judul di kanan
  Widget _buildWorkoutTile(BuildContext context, WorkoutProgram workout) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkoutDetailScreen(workout: workout),
          ),
        );
      },
      child: Container(
        height: 92,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: Image.network(
                workout.imageUrl,
                width: 110,
                height: 92,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 110,
                  color: AppTheme.surfaceHigh,
                  child: const Icon(
                    Icons.fitness_center,
                    color: AppTheme.primaryGold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                workout.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white30,
                size: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Banner tips geser horizontal ("Only with One Dumbbell")
  Widget _buildTipBannerCarousel() {
    return SizedBox(
      height: 220,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildTipCard(
            topColor: AppTheme.primaryGold,
            title: 'Only with One\nDumbbell',
            subtitle: 'How to Perfect Your Work',
            icon: Icons.fitness_center,
          ),
          const SizedBox(width: 14),
          _buildTipCard(
            topColor: const Color(0xFFE6FF00),
            title: 'Core Stability\nBasics',
            subtitle: 'Improve Your Daily Posture',
            icon: Icons.accessibility_new,
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard({
    required Color topColor,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            height: 105,
            width: double.infinity,
            decoration: BoxDecoration(
              color: topColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            child: Icon(icon, size: 54, color: Colors.black87),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
