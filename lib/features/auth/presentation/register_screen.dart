import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../shell/main_shell.dart';
import '../data/user_profile.dart';
import 'auth_form.dart';

/// Layar pendaftaran akun WellMate menggunakan Supabase.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  bool _awaitingVerification = false;

  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Melakukan registrasi menggunakan Supabase Auth.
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
      final error = await auth.register(
        email: _email.text.trim(),
        password: _password.text,
        profile: widget.profile,
      );

      if (!mounted) return;

      if (error != null) {
        setState(() {
          _loading = false;
          _error = error;
        });
        return;
      }

      // Masuk ke Home jika sesi login sudah aktif.
      if (auth.isLoggedIn) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const MainShell()),
          (route) => false,
        );
        return;
      }

      // Jika email belum diverifikasi,
      // jangan langsung masuk ke Home.
      setState(() {
        _loading = false;
        _awaitingVerification = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Pendaftaran gagal: $e';
      });
    }
  }

  /// Tampilan setelah akun berhasil didaftarkan.
  Widget _buildVerificationMessage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const WmBackButton(),

        const SizedBox(height: 60),

        const Center(
          child: Icon(
            Icons.mark_email_unread_outlined,
            color: Colors.amber,
            size: 72,
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'Check your email',
          textAlign: TextAlign.center,
          style: AppText.m(24, weight: FontWeight.w700),
        ),

        const SizedBox(height: 16),

        Text(
          'Akun WellMate berhasil didaftarkan. '
          'Silakan periksa email dan klik link '
          'konfirmasi untuk mengaktifkan akun.',
          textAlign: TextAlign.center,
          style: AppText.m(14, color: AppColors.textMuted),
        ),

        const SizedBox(height: 20),

        Text(
          _email.text.trim(),
          textAlign: TextAlign.center,
          style: AppText.m(15, weight: FontWeight.w700),
        ),

        const SizedBox(height: 24),

        Text(
          'Setelah verifikasi berhasil, '
          'kembali ke halaman Login WellMate.',
          textAlign: TextAlign.center,
          style: AppText.m(13, color: AppColors.textMuted),
        ),

        const SizedBox(height: 30),

        TextButton(
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          child: const Text('Kembali ke awal'),
        ),
      ],
    );
  }

  /// Form registrasi seperti desain awal WellMate.
  Widget _buildRegisterForm() {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WmBackButton(),

            const SizedBox(height: 28),

            Text(
              'Sign up with e-mail',
              style: AppText.m(24, weight: FontWeight.w700),
            ),

            const SizedBox(height: 6),

            Text(
              'Simpan plan ${widget.profile.planName} '
              'untuk ${widget.profile.displayName}.',
              style: AppText.m(13, color: AppColors.textMuted),
            ),

            const SizedBox(height: 30),

            AuthField(
              label: 'Email',
              controller: _email,
              validator: AuthValidators.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),

            const SizedBox(height: 18),

            AuthField(
              label: 'Password',
              controller: _password,
              validator: AuthValidators.newPassword,
              obscure: true,
              autofillHints: const [AutofillHints.newPassword],
            ),

            const SizedBox(height: 18),

            AuthField(
              label: 'Konfirmasi password',
              controller: _confirm,
              validator: AuthValidators.confirm(_password),
              obscure: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),

            if (_error != null) ...[
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      _error!,
                      style: AppText.i(13, color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),

            PrimaryButton(
              label: 'Sign up',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WmScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: _awaitingVerification
              ? _buildVerificationMessage()
              : _buildRegisterForm(),
        ),
      ),
    );
  }
}
