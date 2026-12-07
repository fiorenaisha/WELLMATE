import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../fittrack/presentation/fittrack_widgets.dart';
import '../data/challenge_store.dart';
import 'challenge_detail_screen.dart';

/// CHL-01 "Challange".
class ChallengeListScreen extends StatelessWidget {
  const ChallengeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).challenges;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            HeroHeader(
              image: Assets.challengeHeader,
              height: 215,
              imageWidth: 157,
              alignment: const Alignment(0.35, -1),
              imageOpacity: 0.9,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(21, 0, 21, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Challenge', style: AppText.m(28, weight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    Text(
                      'Short daily challenges designed for a healthier, more active life',
                      style: AppText.m(12, color: AppColors.textSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            for (final c in ChallengeStore.challenges)
              Padding(
                padding: const EdgeInsets.fromLTRB(21, 0, 21, 16),
                child: _ChallengeTile(
                  challenge: c,
                  progress: store.progressOf(c.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeTile extends StatelessWidget {
  const _ChallengeTile({required this.challenge, required this.progress});

  final Challenge challenge;
  final ChallengeProgress? progress;

  @override
  Widget build(BuildContext context) {
    final joined = progress != null;
    final done = progress?.checkIns.length ?? 0;
    return Material(
      color: AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(ChallengeDetailScreen.route(challenge.id)),
        child: SizedBox(
          height: 115,
          child: Row(
            children: [
              const SizedBox(width: 12),
              SizedBox(
                width: 106,
                child: Image.asset(challenge.thumb, height: 100, fit: BoxFit.contain),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(challenge.name, style: AppText.m(15, weight: FontWeight.w700)),
                    if (joined) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Day $done/${challenge.days}',
                        style: AppText.m(11, color: AppColors.button, weight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
