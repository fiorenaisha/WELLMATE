import 'package:flutter/material.dart';

import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/user_profile.dart';
import 'register_screen.dart';

/// ONB-32 / ONB-33 "Your plan is ready!" + lembar pendaftaran.
class PlanReadyScreen extends StatefulWidget {
  const PlanReadyScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<PlanReadyScreen> createState() => _PlanReadyScreenState();
}

class _PlanReadyScreenState extends State<PlanReadyScreen> {
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    // Lembar pendaftaran muncul otomatis seperti ONB-33.
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _sheetOpen = true);
    });
  }

  void _social(String provider) {
    showWmSnack(
      context,
      'Daftar dengan $provider belum tersedia di versi ini. Gunakan "Sign up with e-mail".',
    );
  }

  void _email() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RegisterScreen(profile: widget.profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final perWeek = p.trainingDays.length;
    return WmScaffold(
      streak: false,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 340),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: WmBackButton(onPressed: () => Navigator.of(context).maybePop()),
                  ),
                  const SizedBox(height: 18),
                  Center(child: Text('Your plan is ready!', style: AppText.m(22, weight: FontWeight.w700))),
                  const SizedBox(height: 24),
                  _PlanCard(profile: p),
                  const SizedBox(height: 22),
                  Text('Inside the plan', style: AppText.m(15, weight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  for (final item in const [
                    'Workout guides',
                    'Interactive schedule',
                    'Weight tracking',
                    'Healthy recipes',
                    'Community',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.button, size: 18),
                          const SizedBox(width: 10),
                          Text(item, style: AppText.m(13, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  WmCard(
                    child: Row(
                      children: [
                        Text('$perWeek Workouts', style: AppText.m(18, weight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        Text('Per week', style: AppText.m(12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  if (!_sheetOpen) ...[
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Continue',
                      onPressed: () => setState(() => _sheetOpen = true),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_sheetOpen,
              child: AnimatedOpacity(
                opacity: _sheetOpen ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
                child: GestureDetector(
                  onTap: () => setState(() => _sheetOpen = false),
                  child: const ColoredBox(color: Color(0x8C000000)),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            left: 0,
            right: 0,
            bottom: _sheetOpen ? 0 : -420,
            child: _SignUpSheet(
              onApple: () => _social('Apple'),
              onGoogle: () => _social('Google'),
              onFacebook: () => _social('Facebook'),
              onEmail: _email,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textMuted, size: 22),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppText.m(10, color: AppColors.textMuted)),
                  Text(value, style: AppText.m(14, weight: FontWeight.w500)),
                ],
              ),
            ],
          ),
        );
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 6,
            top: -6,
            bottom: 0,
            child: Image.asset(Assets.planMan, fit: BoxFit.contain),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 190,
                  child: Text(
                    '${profile.planName} for ${profile.displayName}',
                    style: AppText.m(16, weight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 6),
                row(Icons.track_changes_rounded, 'Goal', profile.goal),
                row(Icons.calendar_today_outlined, 'Duration', profile.planDuration),
                row(Icons.fitness_center_rounded, 'Difficulty', profile.difficulty),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignUpSheet extends StatelessWidget {
  const _SignUpSheet({
    required this.onApple,
    required this.onGoogle,
    required this.onFacebook,
    required this.onEmail,
  });

  final VoidCallback onApple;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onEmail;

  @override
  Widget build(BuildContext context) {
    Widget social(Widget icon, String label, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Material(
            color: const Color(0xFF262626),
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: onTap,
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(width: 14),
                    Text(label, style: AppText.m(12, weight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        );

    return Container(
      padding: EdgeInsets.fromLTRB(26, 34, 26, 26 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF151515),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'We’ll sync your profile across all your devices.',
            textAlign: TextAlign.center,
            style: AppText.m(16, weight: FontWeight.w600, height: 1.35),
          ),
          const SizedBox(height: 26),
          social(const Icon(Icons.apple, color: Colors.white, size: 20), 'Continue with Apple', onApple),
          social(
            Text('G', style: AppText.i(18, weight: FontWeight.w700, color: const Color(0xFF4285F4))),
            'Continue with Google',
            onGoogle,
          ),
          social(const Icon(Icons.facebook_rounded, color: Color(0xFF1877F2), size: 22),
              'Continue with Facebook', onFacebook),
          social(const SizedBox.shrink(), 'Sign up with e-mail', onEmail),
        ],
      ),
    );
  }
}
