import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../shell/main_shell.dart';
import 'welcome_screen.dart';

/// Splash Screen WellMate.
///
/// Menampilkan animasi logo dan sapuan emas.
/// Setelah animasi selesai, aplikasi memeriksa
/// status login pengguna dari Supabase Auth.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Timer? _timer;

  // Mencegah navigasi dijalankan lebih dari sekali.
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Inisialisasi animasi splash.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _controller.forward();

    // Menunggu animasi selesai sebelum navigasi.
    _timer = Timer(const Duration(milliseconds: 2700), _goNext);
  }

  /// Memeriksa sesi Supabase lalu membuka halaman tujuan.
  void _goNext() {
    if (!mounted || _hasNavigated) {
      return;
    }

    _hasNavigated = true;

    // Status ini berasal dari AuthStore,
    // yang sudah terhubung dengan Supabase Auth.
    final auth = AppScope.of(context).auth;

    final bool loggedIn = auth.isLoggedIn;

    // Jika sesi aktif, tampilkan Home.
    // Jika tidak, tampilkan Welcome Screen.
    final Widget nextScreen = loggedIn
        ? const MainShell()
        : const WelcomeScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),

        pageBuilder: (context, animation, secondaryAnimation) {
          return nextScreen;
        },

        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final double t = _controller.value;

          // Animasi sapuan emas masuk.
          final double sweepIn = Curves.easeOutCubic.transform(
            ((t - 0.15) / 0.40).clamp(0.0, 1.0).toDouble(),
          );

          // Animasi sapuan emas keluar.
          final double sweepOut = Curves.easeInCubic.transform(
            ((t - 0.55) / 0.20).clamp(0.0, 1.0).toDouble(),
          );

          // Animasi pembesaran logo.
          final double logoScale =
              0.7 +
              0.45 *
                  Curves.easeOutBack.transform(
                    (t / 0.60).clamp(0.0, 1.0).toDouble(),
                  );

          // Animasi kemunculan tulisan WELLMATE.
          final double wordmark = ((t - 0.72) / 0.20)
              .clamp(0.0, 1.0)
              .toDouble();

          final Size screenSize = MediaQuery.of(context).size;

          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                // Efek sapuan emas diagonal.
                Positioned.fill(
                  child: Opacity(
                    opacity: (1 - sweepOut).clamp(0.0, 1.0).toDouble(),
                    child: CustomPaint(
                      painter: _SweepPainter(progress: sweepIn),
                      size: screenSize,
                    ),
                  ),
                ),

                // Logo dan tulisan WellMate di tengah layar.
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

/// Painter untuk animasi sapuan emas diagonal.
class _SweepPainter extends CustomPainter {
  const _SweepPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final double width = size.width;
    final double height = size.height;

    // Membentuk pita emas diagonal.
    final Path path = Path()
      ..moveTo(width * 1.2, -height * 0.1)
      ..lineTo(width * (1.2 - progress), -height * 0.1)
      ..lineTo(width * (0.4 - progress), height * 1.1)
      ..lineTo(width * 1.2, height * 1.1)
      ..close();

    // Warna gradasi khas WellMate.
    final Paint paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [AppColors.goldLight, AppColors.button, AppColors.goldDark],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SweepPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
