import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';

/// FTR-18 "Day Streak!" (frame bernama "profile Community" di Figma).
class DayStreakScreen extends StatelessWidget {
  const DayStreakScreen({super.key});

  static const List<String> _labels = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  void _close(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final activity = AppScope.of(context).activity;
    final streak = activity.currentStreak;
    final today = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day).subtract(Duration(days: 6 - i)),
    );
    final weekly = activity.workoutsThisWeek;
    final keepAlive = weekly >= 2
        ? 'Great job! You reached this week’s goal. Keep it going.'
        : 'Finish at least one more workout in the next 7 days.';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close(context);
      },
      child: WmScaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(21, 10, 21, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: WmBackButton(onPressed: () => _close(context)),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 198,
                  height: 221,
                  child: Stack(
                    children: [
                      Image.asset(Assets.streakFlame, width: 198, height: 221),
                      // Lencana angka streak (menimpa angka bawaan gambar).
                      Positioned(
                        left: 12,
                        bottom: 4,
                        child: Container(
                          width: 66,
                          height: 66,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF7D01),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 5),
                          ),
                          child: Text(
                            '$streak',
                            style: AppText.m(streak > 99 ? 18 : 26, weight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Day Streak!', style: AppText.m(26, weight: FontWeight.w700)),
                const SizedBox(height: 10),
                Text(
                  'The goal is at least 2 workouts a week.',
                  style: AppText.m(12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final d in days)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activity.didWorkoutOn(d) ? AppColors.button : Colors.black,
                            border: Border.all(color: AppColors.button, width: 1.4),
                          ),
                          child: Text(
                            _labels[d.weekday % 7],
                            style: AppText.m(
                              9,
                              weight: FontWeight.w700,
                              color: activity.didWorkoutOn(d) ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                PillButton(
                  label: 'Share',
                  height: 44,
                  width: 150,
                  fontSize: 14,
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text: 'Aku sudah $streak hari streak latihan di WellMate! 🔥 Small Steps, Better Living.',
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9C38A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.button,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.event_available_rounded, size: 18, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keep your streak alive',
                              style: AppText.m(15, weight: FontWeight.w700, color: Colors.black),
                            ),
                            const SizedBox(height: 4),
                            Text(keepAlive, style: AppText.m(11, color: Colors.black87)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
