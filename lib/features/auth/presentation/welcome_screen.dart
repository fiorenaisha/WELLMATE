import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import 'login_screen.dart';
import 'onboarding_flow.dart';

/// ONB-07 "Welcome to Wellmate".
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final TapGestureRecognizer _loginTap = TapGestureRecognizer()..onTap = _openLogin;

  void _openLogin() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
  }

  @override
  void dispose() {
    _loginTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Latar gym gelap + foto atlet.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.68,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.2, -0.4),
                  radius: 1.0,
                  colors: [Color(0xFF3A3A3A), Color(0xFF111111), Colors.black],
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  Assets.welcomeHero,
                  height: size.height * 0.62,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.38,
            left: 0,
            right: 0,
            height: size.height * 0.32,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Colors.black],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 24),
              child: Column(
                children: [
                  const Spacer(),
                  Text('Welcome to Wellmate', style: AppText.m(17, weight: FontWeight.w500)),
                  const SizedBox(height: 14),
                  Text(
                    'Small Steps,',
                    textAlign: TextAlign.center,
                    style: AppText.m(34, weight: FontWeight.w700, height: 1.15),
                  ),
                  Text(
                    'Better Living.',
                    textAlign: TextAlign.center,
                    style: AppText.m(34, weight: FontWeight.w700, color: AppColors.button, height: 1.15),
                  ),
                  const SizedBox(height: 40),
                  PrimaryButton(
                    label: 'Get Started',
                    height: 38,
                    fontSize: 13,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const OnboardingFlow()),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: AppText.m(11, color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: 'Log in',
                          style: AppText.m(11, weight: FontWeight.w600, color: AppColors.button),
                          recognizer: _loginTap,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
