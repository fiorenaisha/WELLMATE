import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../auth/presentation/welcome_screen.dart';
import 'edit_profile_screen.dart';
import 'exercise_packs_screen.dart';
import 'reminders_screen.dart';
import 'sound_screen.dart';
import 'stats_screen.dart';

/// PRF-01 Profile.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _open(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) showWmSnack(context, 'Tidak bisa membuka tautan.');
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Keluar dari akun WellMate di perangkat ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log Out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await AppScope.of(context).auth.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([services.auth, services.activity]),
      builder: (context, _) {
        final user = services.auth.currentUser;
        final a = services.activity;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 440,
                child: Image.asset(Assets.profileBg, fit: BoxFit.cover),
              ),
              const Positioned(
                top: 220,
                left: 0,
                right: 0,
                height: 221,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Colors.black],
                    ),
                  ),
                ),
              ),
              ListView(
                padding: EdgeInsets.fromLTRB(30, MediaQuery.of(context).padding.top + 90, 30, 130),
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: () => _push(context, const EditProfileScreen()),
                      child: Avatar(image: user?.avatarPath, isFile: user?.avatarPath != null, size: 100),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(child: Text(user?.displayName ?? '', style: AppText.m(25, weight: FontWeight.w700))),
                  const SizedBox(height: 40),
                  Material(
                    color: const Color(0xFF151515),
                    borderRadius: BorderRadius.circular(30),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () => _push(context, const StatsScreen()),
                      child: SizedBox(
                        height: 96,
                        child: Row(
                          children: [
                            const SizedBox(width: 28),
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6EEF7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.all(6),
                              child: Image.asset(Assets.statsIcon),
                            ),
                            const SizedBox(width: 22),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Statistics', style: AppText.m(17, weight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check your activites\nand progress',
                                    style: AppText.i(10, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                            const SizedBox(width: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _MiniStat(value: '${a.totalCalories}', label: 'CALORIES')),
                      const SizedBox(width: 17),
                      Expanded(child: _MiniStat(value: '${a.totalWorkouts}', label: 'WORKOUT')),
                      const SizedBox(width: 17),
                      Expanded(child: _MiniStat(value: '${a.totalMinutes}', label: 'MINUTES')),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text('Settings', style: AppText.m(17, weight: FontWeight.w600, color: AppColors.textMuted)),
                  const SizedBox(height: 12),
                  _MenuGroup(
                    items: [
                      _MenuItem(Icons.edit_rounded, 'Edit Profile', () => _push(context, const EditProfileScreen())),
                      _MenuItem(Icons.inventory_2_rounded, 'Exercise Packs',
                          () => _push(context, const ExercisePacksScreen())),
                      _MenuItem(Icons.notifications_rounded, 'Reminders', () => _push(context, const RemindersScreen())),
                      _MenuItem(Icons.volume_up_rounded, 'Sound', () => _push(context, const SoundScreen())),
                      _MenuItem(Icons.logout_rounded, 'Log Out', () => _logout(context), danger: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _MenuGroup(
                    items: [
                      _MenuItem(Icons.star_rate_rounded, 'Rate the App', () {
                        _open(context, 'https://play.google.com/store/search?q=wellmate&c=apps');
                      }),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text('Follow Us', style: AppText.m(17, weight: FontWeight.w600, color: AppColors.textMuted)),
                  const SizedBox(height: 12),
                  _MenuGroup(
                    items: [
                      _MenuItem(Icons.facebook_rounded, 'Facebook', () => _open(context, 'https://www.facebook.com/')),
                      _MenuItem(Icons.camera_alt_outlined, 'Instagram', () => _open(context, 'https://www.instagram.com/')),
                      _MenuItem(Icons.alternate_email_rounded, 'X (Twitter)', () => _open(context, 'https://x.com/')),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Text.rich(
                    TextSpan(
                      text: 'Made with ',
                      children: const [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(Icons.favorite_rounded, size: 14, color: AppColors.danger),
                        ),
                        TextSpan(text: ' in Surabaya and my Team\nTo make the world a healthier place.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: AppText.i(11, color: AppColors.textMuted, height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  Center(child: Text('Wellmate.', style: AppText.m(13, weight: FontWeight.w700, color: AppColors.button))),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 73,
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 4))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(child: Text(value, style: AppText.m(24, weight: FontWeight.w800))),
          Text(label, style: AppText.i(10)),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.label, this.onTap, {this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: items[i].onTap,
                child: Container(
                  height: 68,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    border: i == items.length - 1
                        ? null
                        : const Border(bottom: BorderSide(color: Color(0xFF242424))),
                  ),
                  child: Row(
                    children: [
                      Icon(items[i].icon, color: items[i].danger ? AppColors.danger : const Color(0xFFBDBDBD), size: 26),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Text(
                          items[i].label,
                          style: AppText.m(15, weight: FontWeight.w600, color: items[i].danger ? AppColors.danger : Colors.white),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFFBDBDBD), size: 28),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
