import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../shell/main_shell.dart';
import 'auth_form.dart';
import 'onboarding_flow.dart';

/// Halaman Login WellMate menggunakan Supabase Auth.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Membuka halaman utama setelah login berhasil.
  void _openHome() {
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  /// Melakukan Login menggunakan Supabase Authentication.
  Future<void> _submit() async {
    if (_loading) return;

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = AppScope.of(context).auth;

    try {
      // Login dengan email dan password Supabase.
      final error = await auth.login(
        email: _email.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      // Menampilkan pesan jika Login gagal.
      if (error != null) {
        setState(() {
          _loading = false;
          _error = error;
        });
        return;
      }

      // Memastikan sesi Supabase benar-benar aktif.
      if (!auth.isLoggedIn) {
        setState(() {
          _loading = false;
          _error =
              'Login belum berhasil. '
              'Pastikan email sudah diverifikasi.';
        });
        return;
      }

      // Login berhasil dan sesi aktif.
      _openHome();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Terjadi kesalahan saat Login: $e';
      });
    }
  }

  /// Menampilkan pesan error Login.
  Widget _buildError() {
    if (_error == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_error!, style: AppText.i(13, color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  /// Navigasi menuju halaman onboarding.
  void _openOnboarding() {
    if (_loading) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const OnboardingFlow()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WmScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WmBackButton(),

                  const SizedBox(height: 28),

                  Center(child: Image.asset(Assets.logo, width: 72)),

                  const SizedBox(height: 24),

                  Text(
                    'Welcome back!',
                    style: AppText.m(26, weight: FontWeight.w700),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Log in to continue your small steps.',
                    style: AppText.m(13, color: AppColors.textMuted),
                  ),

                  const SizedBox(height: 30),

                  // EMAIL
                  AuthField(
                    label: 'Email',
                    controller: _email,
                    validator: AuthValidators.email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                  ),

                  const SizedBox(height: 18),

                  // PASSWORD
                  AuthField(
                    label: 'Password',
                    controller: _password,
                    validator: AuthValidators.password,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    autofillHints: const [AutofillHints.password],
                  ),

                  // ERROR MESSAGE
                  _buildError(),

                  const SizedBox(height: 32),

                  // LOGIN BUTTON
                  PrimaryButton(
                    label: 'Log in',
                    loading: _loading,
                    onPressed: _submit,
                  ),

                  const SizedBox(height: 18),

                  // GET STARTED
                  Center(
                    child: TextButton(
                      onPressed: _openOnboarding,
                      child: Text.rich(
                        TextSpan(
                          text: 'Belum punya akun? ',
                          style: AppText.m(12, color: AppColors.textSecondary),
                          children: [
                            TextSpan(
                              text: 'Get Started',
                              style: AppText.m(
                                12,
                                weight: FontWeight.w700,
                                color: AppColors.button,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
