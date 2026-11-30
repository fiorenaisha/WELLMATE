import 'package:flutter/material.dart';

// Pengaturan tema Material Design 3 untuk aplikasi WellMate
class AppTheme {
  // Palet warna utama sesuai desain UI/UX
  static const Color backgroundBlack = Color(0xFF000000);
  static const Color surfaceCard = Color(0xFF161618);
  static const Color surfaceHigh = Color(0xFF222226);
  static const Color primaryGold = Color(0xFFFDB913);
  static const Color successGreen = Color(0xFF1CE5A6);
  static const Color calorieOrange = Color(0xFFFF6B35);
  static const Color durationBlue = Color(0xFF2563EB);

  // Tema gelap utama dengan Material Design 3
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryGold,
      brightness: Brightness.dark,
      primary: primaryGold,
      onPrimary: Colors.black,
      secondary: primaryGold,
      onSecondary: Colors.black,
      surface: backgroundBlack,
      onSurface: Colors.white,
      onSurfaceVariant: Colors.white70,
      surfaceContainer: surfaceCard,
      surfaceContainerHigh: surfaceHigh,
    );

    // Skala tipografi Material Design 3
    const textTheme = TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Colors.white70,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,

      // Gaya tombol utama berbentuk kapsul kuning
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Gaya Switch Material 3 sesuai toggle kuning di desain
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return const Color(0xFF3A3A3C);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
