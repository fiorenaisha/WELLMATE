import 'package:flutter/material.dart';

/// Palet warna WellMate, diambil dari Figma (section "HASIL AKHIR").
class AppColors {
  AppColors._();

  /// Swatch "Primary" di board komponen.
  static const Color primary = Color(0xFFFFD700);

  /// Kuning tombol (Get Started, Continue, Join, dll).
  static const Color button = Color(0xFFFEBB01);

  /// Aksen teks (ACTIVE STREAK, angka streak).
  static const Color accent = Color(0xFFFEBB01);

  static const Color goldLight = Color(0xFFFFD04E);
  static const Color goldDark = Color(0xFFE09900);

  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF1C1C1E);
  static const Color surfaceAlt = Color(0xFF161616);
  static const Color surfaceRaised = Color(0xFF242424);
  static const Color nav = Color(0xFF141414);
  static const Color divider = Color(0xFF2C2C2E);
  static const Color backButton = Color(0xFF2A2A2A);
  static const Color placeholder = Color(0xFFD9D9D9);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFE2E2E2);
  static const Color textMuted = Color(0xFF9E9E9E);
  static const Color textBeige = Color(0xFFD4C4AB);

  /// Kartu daftar People / Community (kuning gelap).
  static const Color olive = Color(0xFF7A5C00);

  /// Lingkaran "Check-in Succed".
  static const Color success = Color(0xFF14E5C0);

  static const Color danger = Color(0xFFE5484D);

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [goldLight, goldDark],
    stops: [0, 0.7],
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [Color(0xFF414141), Color(0xFF000000)],
    stops: [0, 0.7],
  );
}
