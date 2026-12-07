import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/wm_widgets.dart';
import '../challenge/presentation/challenge_list_screen.dart';
import '../home/home_screen.dart';
import '../profile/presentation/stats_screen.dart';
import 'data/workout_catalog.dart';
import 'presentation/category_list_screen.dart';
import 'presentation/fittrack_widgets.dart';
import 'presentation/program_detail_screen.dart';

/// Layar utama Fit Track (FTR-01).
///
/// File ini berasal dari branch feature/fittrack-nutrifit (Christabel
/// Arrowina). Struktur kontennya dipertahankan (kategori, grafik Weight,
/// Workouts) dan tampilannya disesuaikan dengan Figma.
class FitTrackScreen extends StatelessWidget {
  const FitTrackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activity = AppScope.of(context).activity;
    return WmScaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(21, 20, 21, 130),
          children: [
            Text('Fit Track', style: AppText.m(35, weight: FontWeight.w700)),
            const SizedBox(height: 18),
            CategoryCard(
              title: 'Strength',
              image: Assets.catStrength,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoryListScreen(category: 'strength'),
                ),
              ),
            ),
            CategoryCard(
              title: 'Cardio',
              image: Assets.catCardio,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoryListScreen(category: 'cardio'),
                ),
              ),
            ),
            CategoryCard(
              title: 'Challenge',
              image: Assets.catChallenge,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ChallengeListScreen()),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Weight', style: AppText.m(25, weight: FontWeight.w700)),
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const StatsScreen()),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: [
                        Text('Lihat detail', style: AppText.m(11, color: AppColors.textMuted)),
                        const SizedBox(width: 2),
                        const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: activity,
              builder: (context, _) => TapScale(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const StatsScreen()),
                ),
                child: WeightChart(values: activity.weights.map((w) => w.kg).toList()),
              ),
            ),
            const SizedBox(height: 22),
            Text('Workouts', style: AppText.m(25, weight: FontWeight.w700)),
            const SizedBox(height: 12),
            SizedBox(
              height: 213,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: WorkoutCatalog.programs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final p = WorkoutCatalog.programs[i];
                  return ActivityImageCard(
                    title: p.name,
                    calories: '${p.calories} cal',
                    minutes: '${p.minutes} min',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ProgramDetailScreen(program: p)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
