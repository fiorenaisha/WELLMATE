import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';

// Layar "cek email" setelah register saat konfirmasi email aktif
class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  // Jeda kirim ulang agar tidak kena batas pengiriman email Supabase
  static const int _cooldownSeconds = 60;

  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;
  bool _justResent = false;

  @override
  void initState() {
    super.initState();
    _startCooldown(initial: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown({bool initial = false}) {
    _timer?.cancel();
    if (!initial) setState(() => _secondsLeft = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
      }
      if (mounted) setState(() => _secondsLeft--);
    });
  }

  Future<void> _resend() async {
    final ok = await context.read<AuthProvider>().resendConfirmation(
          widget.email,
        );
    if (!mounted) return;
    if (ok) {
      setState(() => _justResent = true);
      _startCooldown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final canResend = _secondsLeft <= 0 && !auth.isLoading;

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.mark_email_unread_outlined,
            size: 64,
            color: AppTheme.primaryGold,
          ),
          const SizedBox(height: 16),
          Text(
            'Cek email kamu',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Kami mengirim link konfirmasi ke\n${widget.email}.\n'
            'Buka link tersebut, lalu kembali ke sini dan login.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (auth.errorMessage != null) ...[
            AuthErrorBox(message: auth.errorMessage!),
            const SizedBox(height: 16),
          ],
          if (_justResent && auth.errorMessage == null) ...[
            const Text(
              'Email konfirmasi dikirim ulang.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.successGreen),
            ),
            const SizedBox(height: 16),
          ],
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            ),
            child: const Text('Saya sudah konfirmasi, Log in'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: canResend ? _resend : null,
            child: Text(
              _secondsLeft > 0
                  ? 'Kirim ulang email ($_secondsLeft dtk)'
                  : 'Kirim ulang email',
            ),
          ),
        ],
      ),
    );
  }
}
