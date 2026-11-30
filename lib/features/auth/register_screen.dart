import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import 'auth_validators.dart';
import 'auth_widgets.dart';
import 'email_verification_screen.dart';
import 'login_screen.dart';

// Layar pendaftaran akun baru
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();

    final result = await context.read<AuthProvider>().signUp(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (result == null || !mounted) return;

    switch (result) {
      case SignUpResult.signedIn:
        // Konfirmasi email nonaktif: user sudah login, tutup layar auth
        Navigator.of(context).popUntil((route) => route.isFirst);
      case SignUpResult.needsEmailVerification:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) =>
                EmailVerificationScreen(email: _emailController.text.trim()),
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
            Text('Sign Up', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Buat akun untuk mulai hidup lebih sehat.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: 'Nama',
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: AuthValidators.name,
            ),
            const SizedBox(height: 16),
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
              textInputAction: TextInputAction.next,
              validator: AuthValidators.registerPassword,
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
            AuthTextField(
              label: 'Konfirmasi password',
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (value) => AuthValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            if (auth.errorMessage != null) ...[
              AuthErrorBox(message: auth.errorMessage!),
              const SizedBox(height: 16),
            ],
            AuthPrimaryButton(
              label: 'Sign Up',
              isLoading: auth.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: auth.isLoading
                  ? null
                  : () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
              child: const Text('Sudah punya akun? Log in'),
            ),
          ],
        ),
      ),
    );
  }
}
