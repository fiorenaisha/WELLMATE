import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/wm_widgets.dart';
import '../challenge/data/challenge_store.dart';
import '../challenge/presentation/challenge_detail_screen.dart';
import '../fittrack/data/workout_catalog.dart';
import '../fittrack/presentation/program_detail_screen.dart';
import '../shell/main_shell.dart';

/// HOM-01 / HOM-02.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Good Morning!';
    if (h < 15) return 'Good Afternoon!';
    if (h < 19) return 'Good Evening!';
    return 'Good Night!';
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([services.auth, services.activity]),
      builder: (context, _) {
        final user = services.auth.currentUser;
        final activity = services.activity;
        final target = (user?.trainingDays.length ?? 4).clamp(1, 7);
        return WmScaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(21, 24, 21, 130),
              children: [
                // Header
                GestureDetector(
                  onTap: () => MainShell.of(context)?.goTo(MainShellState.profile),
                  child: Row(
                    children: [
                      Avatar(
                        image: user?.avatarPath,
                        isFile: user?.avatarPath != null,
                        size: 60,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_greeting(), style: AppText.m(13, weight: FontWeight.w300)),
                            Text(
                              user?.displayName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.m(25, weight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 52),
                _StreakCard(current: activity.currentStreak, best: activity.bestStreak),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Completed\nexercises',
                        value: '${activity.workoutsThisWeek.clamp(0, target)}/$target',
                        icon: Icons.fitness_center_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        title: 'Burned\nkcal',
                        value: '${activity.caloriesToday}',
                        icon: Icons.local_fire_department_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _WeeklySchedule(
                  trainingDays: user?.trainingDays ?? const [0, 2, 4, 5],
                  didWorkout: activity.didWorkoutOn,
                ),
                const SizedBox(height: 24),
                Text('Today’s Activity', style: AppText.sectionTitle),
                const SizedBox(height: 12),
                SizedBox(
                  height: 213,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: WorkoutCatalog.todaysActivity.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final p = WorkoutCatalog.todaysActivity[i];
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
                const SizedBox(height: 24),
                Text('Simple fit challenges', style: AppText.sectionTitle),
                const SizedBox(height: 12),
                SizedBox(
                  height: 213,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: ChallengeStore.challenges.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final c = ChallengeStore.challenges[i];
                      return ActivityImageCard(
                        title: c.name,
                        calories: '${c.caloriesPerDay} cal',
                        minutes: '${c.days} days',
                        image: c.hero,
                        imageFit: BoxFit.contain,
                        onTap: () => Navigator.of(context).push(ChallengeDetailScreen.route(c.id)),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.current, required this.best});

  final int current;
  final int best;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 192,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 2, offset: Offset(0, 4))],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation),
            child: Image.asset(Assets.homeStreakBg, fit: BoxFit.cover),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF121414), Color(0x99121414), Color(0x00121414)],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          Positioned(
            right: 32,
            top: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.local_fire_department_rounded, size: 75, color: AppColors.accent),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 31),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVE STREAK',
                  style: AppText.m(16, color: AppColors.accent, letterSpacing: 1.6),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$current',
                      style: AppText.m(
                        64,
                        weight: FontWeight.w800,
                        color: AppColors.accent,
                        letterSpacing: -2.56,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('DAYS', style: AppText.m(24, weight: FontWeight.w700, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Personal Best: $best Days',
                  style: AppText.i(16, color: AppColors.textBeige),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.m(15, weight: FontWeight.w600, color: Colors.black, height: 1.15),
                ),
              ),
              Icon(icon, color: Colors.black, size: 28),
            ],
          ),
          const Spacer(),
          Text(value, style: AppText.m(30, weight: FontWeight.w800, color: Colors.black)),
        ],
      ),
    );
  }
}

class _WeeklySchedule extends StatelessWidget {
  const _WeeklySchedule({required this.trainingDays, required this.didWorkout});

  final List<int> trainingDays;
  final bool Function(DateTime day) didWorkout;

  static const List<String> _labels = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startOfWeek = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: today.weekday % 7));
    return Container(
      height: 100,
      padding: const EdgeInsets.fromLTRB(41, 14, 41, 12),
      decoration: BoxDecoration(
        gradient: AppColors.darkCardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly Schedule', style: AppText.i(15, weight: FontWeight.w600)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                _DayDot(
                  label: _labels[i],
                  planned: trainingDays.contains(i),
                  done: didWorkout(startOfWeek.add(Duration(days: i))),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.label, required this.planned, required this.done});

  final String label;
  final bool planned;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final active = planned || done;
    return Semantics(
      label: '$label ${active ? 'hari latihan' : 'hari istirahat'}${done ? ', selesai' : ''}',
      child: Column(
        children: [
          Text(label, style: AppText.i(10, weight: FontWeight.w300)),
          const SizedBox(height: 6),
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.button : const Color(0xFF6B6B6B),
              border: done ? Border.all(color: Colors.white, width: 1.5) : null,
            ),
            child: Icon(
              active ? Icons.check_rounded : Icons.close_rounded,
              size: 14,
              color: active ? Colors.white : const Color(0xFF3A3A3A),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu gambar "Today’s Activity" (234×213, radius 16) dengan chip kalori & menit.
class ActivityImageCard extends StatelessWidget {
  const ActivityImageCard({
    super.key,
    required this.title,
    required this.calories,
    required this.minutes,
    required this.onTap,
    this.image = Assets.activityCard,
    this.imageFit = BoxFit.cover,
    this.width = 234,
  });

  final String title;
  final String calories;
  final String minutes;
  final VoidCallback onTap;
  final String image;
  final BoxFit imageFit;
  final double width;

  @override
  Widget build(BuildContext context) {
    Widget chip(IconData icon, String text) => Container(
          height: 29,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(33),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: icon == Icons.local_fire_department_outlined ? const Color(0xFFFF7A1A) : const Color(0xFF3D6BFF)),
              const SizedBox(width: 4),
              Text(text, style: AppText.i(10)),
            ],
          ),
        );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(image, fit: imageFit, alignment: Alignment.center),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x332D2D2D), Color(0xB3000000)],
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.i(15, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      chip(Icons.local_fire_department_outlined, calories),
                      const SizedBox(width: 7),
                      chip(Icons.schedule_rounded, minutes),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
