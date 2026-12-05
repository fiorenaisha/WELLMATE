import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

class AppTheme {
  AppTheme._();

  /// Dekorasi field gelap terisi (dipakai eksplisit agar tidak bergantung
  /// pada tipe InputDecorationTheme yang berubah antar versi Flutter).
  static InputDecoration filledField({
    String? hint,
    Widget? suffixIcon,
    Color fill = AppColors.surface,
    double radius = 14,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    String? counterText,
  }) {
    OutlineInputBorder border(Color? color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: color == null ? BorderSide.none : BorderSide(color: color),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.i(13, color: AppColors.textMuted),
      filled: true,
      fillColor: fill,
      suffixIcon: suffixIcon,
      contentPadding: padding,
      counterText: counterText,
      border: border(null),
      enabledBorder: border(null),
      focusedBorder: border(AppColors.button),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppText.montserrat,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.button,
        onPrimary: Colors.black,
        secondary: AppColors.primary,
        onSecondary: Colors.black,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.danger,
      ),
    );

    return base.copyWith(
      splashFactory: InkRipple.splashFactory,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: AppText.i(13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: AppText.m(17, weight: FontWeight.w700),
        contentTextStyle: AppText.i(14, color: AppColors.textSecondary),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.button,
        selectionHandleColor: AppColors.button,
      ),
    );
  }
}

/// Bouncing scroll tanpa efek stretch, dari branch feature/fittrack-nutrifit
/// (Christabel Arrowina), dipakai di seluruh aplikasi.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
