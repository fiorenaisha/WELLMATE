import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'auth_validators.dart';
import 'auth_widgets.dart';
import 'email_verification_screen.dart';
import 'register_screen.dart';

// Layar login dengan email dan password
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    // Bersihkan error lama dari layar sebelumnya
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();

    final ok = await context.read<AuthProvider>().signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );

    // Setelah login, AuthGate otomatis menampilkan halaman utama.
    // Layar yang menumpuk di atasnya ditutup agar halaman utama terlihat.
    if (ok && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  // Dipakai saat login ditolak karena email belum dikonfirmasi
  Future<void> _resendConfirmation() async {
    final email = _emailController.text.trim();
    if (AuthValidators.email(email) != null) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.resendConfirmation(email);
    if (ok && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EmailVerificationScreen(email: email),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Log in', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Masuk untuk lanjut ke WellMate.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: 'Email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: AuthValidators.email,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Password',
              controller: _passwordController,
              obscureText: _hidePassword,
              textInputAction: TextInputAction.done,
              validator: AuthValidators.loginPassword,
              onFieldSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                tooltip:
                    _hidePassword ? 'Tampilkan password' : 'Sembunyikan password',
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(
                  _hidePassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white70,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (auth.errorMessage != null) ...[
              AuthErrorBox(message: auth.errorMessage!),
              const SizedBox(height: 8),
            ],
            if (auth.needsConfirmation)
              TextButton(
                onPressed: auth.isLoading ? null : _resendConfirmation,
                child: const Text('Kirim ulang email konfirmasi'),
              ),
            const SizedBox(height: 8),
            AuthPrimaryButton(
              label: 'Log in',
              isLoading: auth.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: auth.isLoading
                  ? null
                  : () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const RegisterScreen(),
                        ),
                      ),
              child: const Text('Belum punya akun? Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}
