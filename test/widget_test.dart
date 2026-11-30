import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_flutter_app/features/auth/auth_gate.dart';
import 'package:praktikum_flutter_app/features/auth/login_screen.dart';
import 'package:praktikum_flutter_app/features/auth/register_screen.dart';
import 'package:praktikum_flutter_app/providers/auth_provider.dart';
import 'package:praktikum_flutter_app/services/auth_service.dart';
import 'package:praktikum_flutter_app/theme/app_theme.dart';
import 'package:provider/provider.dart';

import 'support/fake_auth_service.dart';

// Membungkus layar dengan tema dan AuthProvider palsu
Widget _wrap(Widget child, AuthProvider provider) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: provider,
    child: MaterialApp(theme: AppTheme.darkTheme, home: child),
  );
}

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  late FakeAuthService service;
  late AuthProvider provider;

  setUp(() {
    service = FakeAuthService();
    provider = AuthProvider(service);
  });

  tearDown(() => provider.dispose());

  testWidgets('AuthGate menampilkan Welcome saat belum login', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _wrap(const AuthGate(signedIn: Text('HALAMAN UTAMA')), provider),
    );

    expect(find.text('Welcome to WellMate'), findsOneWidget);
    expect(find.text('HALAMAN UTAMA'), findsNothing);
  });

  testWidgets('AuthGate pindah ke halaman utama setelah login', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _wrap(const AuthGate(signedIn: Text('HALAMAN UTAMA')), provider),
    );

    service.emitUser(FakeAuthService.buildUser());
    await tester.pump();
    await tester.pump();

    expect(find.text('HALAMAN UTAMA'), findsOneWidget);
    expect(find.text('Welcome to WellMate'), findsNothing);
  });

  testWidgets('Login: form kosong menampilkan pesan validasi', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_wrap(const LoginScreen(), provider));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump();

    expect(find.text('Masukkan email.'), findsOneWidget);
    expect(find.text('Masukkan password.'), findsOneWidget);
    expect(service.signInCalls, 0);
  });

  testWidgets('Login: kredensial salah menampilkan pesan error', (tester) async {
    _useTallScreen(tester);
    service.failure = const AuthFailure(
      'Email atau password salah.',
      code: 'invalid_credentials',
    );
    await tester.pumpWidget(_wrap(const LoginScreen(), provider));

    await tester.enterText(find.byType(TextFormField).at(0), 'ren@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump();
    await tester.pump();

    expect(service.signInCalls, 1);
    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('Register: password tidak sama ditolak', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_wrap(const RegisterScreen(), provider));

    await tester.enterText(find.byType(TextFormField).at(0), 'Ren');
    await tester.enterText(find.byType(TextFormField).at(1), 'ren@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(3), 'secret2');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pump();

    expect(find.text('Kedua password harus sama.'), findsOneWidget);
    expect(service.signUpCalls, 0);
  });

  testWidgets('Register: berhasil membuka layar cek email', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_wrap(const RegisterScreen(), provider));

    await tester.enterText(find.byType(TextFormField).at(0), 'Ren');
    await tester.enterText(find.byType(TextFormField).at(1), 'ren@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(3), 'secret1');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(service.signUpCalls, 1);
    expect(find.text('Cek email kamu'), findsOneWidget);

    // Timer cooldown dihentikan saat layar dilepas
    await tester.pumpWidget(const SizedBox());
  });
}
