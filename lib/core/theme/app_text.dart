import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tipografi dari Figma: Montserrat untuk judul & angka, Inter untuk label.
class AppText {
  AppText._();

  static const String montserrat = 'Montserrat';
  static const String inter = 'Inter';

  static TextStyle m(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: montserrat,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle i(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: inter,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // Gaya yang sering dipakai.
  static TextStyle get screenTitle => m(32, weight: FontWeight.w700);
  static TextStyle get appBarTitle => m(18, weight: FontWeight.w600);
  static TextStyle get questionTitle => m(20, weight: FontWeight.w700, height: 1.25);
  static TextStyle get sectionTitle => i(25, weight: FontWeight.w600);
  static TextStyle get sectionTitleSmall => m(20, weight: FontWeight.w700);
  static TextStyle get button => m(15, weight: FontWeight.w700, color: Colors.black);
  static TextStyle get body => i(14, color: AppColors.textSecondary, height: 1.4);
  static TextStyle get caption => i(11, color: AppColors.textMuted);
}
