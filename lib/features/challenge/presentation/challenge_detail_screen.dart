import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../fittrack/presentation/fittrack_widgets.dart';
import '../data/challenge_store.dart';
import 'checkin_screens.dart';

/// Detail challenge:
/// CHL-02 (belum join), CHL-04 (sudah join, 0%), CHL-08 (progress + Good Job!).
class ChallengeDetailScreen extends StatelessWidget {
  const ChallengeDetailScreen({super.key, required this.challengeId});

  final String challengeId;

  static const String routeName = 'challenge-detail';

  static Route<void> route(String challengeId) => MaterialPageRoute<void>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => ChallengeDetailScreen(challengeId: challengeId),
      );

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).challenges;
    final c = ChallengeStore.byId(challengeId);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final progress = store.progressOf(c.id);
        final joined = progress != null;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  HeroHeader(
                    image: c.hero,
                    height: joined ? 250 : 470,
                    imageWidth: joined ? 260 : 350,
                    alignment: const Alignment(0.3, -0.6),
                    imageOpacity: 0.95,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 21),
                      child: Column(
                        children: [
                          Text(c.name, style: AppText.m(24, weight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(
                            c.description,
                            textAlign: TextAlign.center,
                            style: AppText.m(12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 10),
                          StatChips(left: '${c.caloriesPerDay} calories/\ndays', right: '${c.days} Days'),
                        ],
                      ),
                    ),
                  ),
                  if (joined) ...[
                    const SizedBox(height: 20),
                    _ProgressCard(challenge: c, progress: progress),
                    const SizedBox(height: 22),
                    _StatsCard(challenge: c, progress: progress),
                  ],
                ],
              ),
              Positioned(
                left: 21,
                right: 21,
                bottom: 30 + MediaQuery.of(context).padding.bottom,
                child: _primaryAction(context, store, c, progress),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _primaryAction(
    BuildContext context,
    ChallengeStore store,
    Challenge c,
    ChallengeProgress? progress,
  ) {
    if (progress == null) {
      return PrimaryButton(
        label: 'Join Challenge',
        onPressed: () async {
          await store.join(c.id);
          if (!context.mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => JoinSuccessScreen(challengeId: c.id)),
          );
        },
      );
    }
    if (progress.checkIns.length >= c.days) {
      return PrimaryButton(label: 'Challenge Completed 🎉', onPressed: null);
    }
    if (progress.checkedInToday) {
      return PrimaryButton(
        label: 'Good Job!',
        onPressed: () => showWmSnack(context, 'Check-in hari ini sudah selesai. Sampai besok!'),
      );
    }
    return PrimaryButton(
      label: 'Check in hari ini',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CheckInDayScreen(challengeId: c.id)),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.challenge, required this.progress});

  final Challenge challenge;
  final ChallengeProgress progress;

  @override
  Widget build(BuildContext context) {
    final fraction = (progress.checkIns.length / challenge.days).clamp(0.0, 1.0).toDouble();
    final percent = (fraction * 100).round();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: WmCard(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Progress', style: AppText.m(18, weight: FontWeight.w700)),
            const SizedBox(height: 28),
            Row(
              children: [
                Text('$percent%', style: AppText.i(10)),
                const Spacer(),
                Text('100%', style: AppText.i(10)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF3A3A3C)),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: fraction == 0 ? 0.0 : fraction.clamp(0.06, 1.0).toDouble(),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.button,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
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

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.challenge, required this.progress});

  final Challenge challenge;
  final ChallengeProgress progress;

  @override
  Widget build(BuildContext context) {
    final calories = (progress.totalReps * challenge.caloriesPerRep).round();
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Text(label, style: AppText.i(15)),
              const Spacer(),
              Text(value, style: AppText.i(15)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik', style: AppText.m(18, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          WmCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Column(
              children: [
                row('Total ${challenge.unit}', '${progress.totalReps}'),
                row('Check-in', '${progress.checkIns.length} hari'),
                row('Kalori terbakar', '$calories'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
