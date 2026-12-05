import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tipografía: Newsreader (serif de lectura) para títulos y Manrope para la
/// interfaz y el texto corrido.
abstract final class AppTypography {
  static TextStyle _serif(
    double size, {
    double height = 1.15,
    FontWeight weight = FontWeight.w600,
    double letterSpacing = -0.3,
  }) {
    return GoogleFonts.newsreader(
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: AppColors.slate,
    );
  }

  static TextStyle _sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    double letterSpacing = 0,
    Color color = AppColors.slate,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: _serif(56, height: 1.02, letterSpacing: -1.4),
      displayMedium: _serif(44, height: 1.05, letterSpacing: -1.0),
      displaySmall: _serif(34, height: 1.1, letterSpacing: -0.6),
      headlineLarge: _serif(30, height: 1.15),
      headlineMedium: _serif(26, height: 1.18),
      headlineSmall: _serif(22, height: 1.22, letterSpacing: -0.2),
      titleLarge: _sans(19, weight: FontWeight.w700, height: 1.3),
      titleMedium: _sans(16, weight: FontWeight.w700, height: 1.35),
      titleSmall: _sans(14, weight: FontWeight.w700, height: 1.35),
      bodyLarge: _sans(16, height: 1.55),
      bodyMedium: _sans(14, height: 1.55),
      bodySmall: _sans(12.5, height: 1.5, color: AppColors.slateSoft),
      labelLarge: _sans(14, weight: FontWeight.w700, letterSpacing: 0.1),
      labelMedium: _sans(
        12,
        weight: FontWeight.w600,
        letterSpacing: 0.2,
        color: AppColors.slateSoft,
      ),
      labelSmall: _sans(
        11,
        weight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.slateSoft,
      ),
    );
  }
}
