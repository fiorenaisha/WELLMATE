import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/activity_store.dart';
import '../data/workout_catalog.dart';
import 'day_streak_screen.dart';
import 'fittrack_widgets.dart';

/// FTR-17 "Workout Completed!". Latihan dicatat ke riwayat saat layar dibuka.
class WorkoutCompletedScreen extends StatefulWidget {
  const WorkoutCompletedScreen({super.key, required this.program, required this.warmup});

  final WorkoutProgram program;
  final bool warmup;

  @override
  State<WorkoutCompletedScreen> createState() => _WorkoutCompletedScreenState();
}

class _WorkoutCompletedScreenState extends State<WorkoutCompletedScreen> {
  bool _saved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_saved) return;
    _saved = true;
    final p = widget.program;
    final groups = p.groupsWith(warmup: widget.warmup);
    AppScope.of(context).activity.addWorkout(
          WorkoutLog(
            date: DateTime.now(),
            programId: p.id,
            programName: p.name,
            calories: p.caloriesWith(warmup: widget.warmup),
            minutes: p.minutesWith(warmup: widget.warmup),
            exercises: groups.fold<int>(0, (s, g) => s + g.length),
          ),
        );
  }

  void _continue() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DayStreakScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.program;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _continue();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.45,
                        child: Image.asset(p.hero, fit: BoxFit.contain, alignment: Alignment.topCenter),
                      ),
                    ),
                    const Positioned.fill(child: GoldStreak()),
                    Padding(
                      padding: EdgeInsets.fromLTRB(21, MediaQuery.of(context).padding.top + 110, 21, 24),
                      child: Column(
                        children: [
                          Text(p.name, style: AppText.m(12, color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text('Workout Completed!', style: AppText.m(26, weight: FontWeight.w700)),
                          const SizedBox(height: 16),
                          StatChips(
                            left: '${p.caloriesWith(warmup: widget.warmup)} calories',
                            right: '${p.minutesWith(warmup: widget.warmup)} minutes',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(21, 8, 21, 6),
                  child: Text('Review Exercises', style: AppText.m(25, weight: FontWeight.w700)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 21),
                  child: ExerciseList(groups: p.groupsWith(warmup: widget.warmup)),
                ),
              ],
            ),
            Positioned(
              left: 21,
              right: 21,
              bottom: 24 + MediaQuery.of(context).padding.bottom,
              child: PrimaryButton(label: 'Continue', onPressed: _continue),
            ),
          ],
        ),
      ),
    );
  }
}
