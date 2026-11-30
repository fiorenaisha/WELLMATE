import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'welcome_screen.dart';

// Penentu layar awal: sudah login masuk halaman utama, belum login ke Welcome
class AuthGate extends StatelessWidget {
  // Halaman utama yang ditampilkan setelah login
  final Widget signedIn;

  const AuthGate({super.key, required this.signedIn});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.select<AuthProvider, bool>((a) => a.isLoggedIn);
    return isLoggedIn ? signedIn : const WelcomeScreen();
  }
}
