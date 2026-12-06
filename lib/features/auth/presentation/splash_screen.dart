import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../shell/main_shell.dart';
import 'welcome_screen.dart';

/// Splash animasi (frame intro-16 s.d. intro-6, ONB-01..06):
/// logo kecil → sapuan emas diagonal → logo + tulisan WELLMATE.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2700), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final loggedIn = AppScope.of(context).auth.isLoggedIn;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => loggedIn ? const MainShell() : const WelcomeScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          // 0.15–0.55: sapuan emas masuk; 0.55–0.75: keluar.
          final sweepIn = Curves.easeOutCubic.transform(((t - 0.15) / 0.4).clamp(0.0, 1.0).toDouble());
          final sweepOut = Curves.easeInCubic.transform(((t - 0.55) / 0.2).clamp(0.0, 1.0).toDouble());
          final logoScale = 0.7 + 0.45 * Curves.easeOutBack.transform((t / 0.6).clamp(0.0, 1.0).toDouble());
          final wordmark = ((t - 0.72) / 0.2).clamp(0.0, 1.0).toDouble();
          final size = MediaQuery.of(context).size;
          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: (1 - sweepOut).clamp(0.0, 1.0).toDouble(),
                    child: CustomPaint(
                      painter: _SweepPainter(progress: sweepIn),
                      size: size,
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: logoScale,
                        child: Image.asset(Assets.logo, width: 140),
                      ),
                      const SizedBox(height: 18),
                      Opacity(
                        opacity: wordmark,
                        child: Text(
                          'WELLMATE',
                          style: AppText.m(
                            24,
                            weight: FontWeight.w500,
                            color: AppColors.button,
                            letterSpacing: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  _SweepPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final w = size.width;
    final h = size.height;
    // Pita emas diagonal dari kanan atas ke kiri bawah.
    final path = Path()
      ..moveTo(w * 1.2, -h * 0.1)
      ..lineTo(w * (1.2 - 1.0 * progress), -h * 0.1)
      ..lineTo(w * (0.4 - 1.0 * progress), h * 1.1)
      ..lineTo(w * 0.4 + w * 0.8, h * 1.1)
      ..close();
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [AppColors.goldLight, AppColors.button, AppColors.goldDark],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SweepPainter old) => old.progress != progress;
}
