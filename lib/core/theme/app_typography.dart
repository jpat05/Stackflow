import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Editorial typography: a serif display voice over a calm sans body.
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 56,
        height: 1.02,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        color: AppColors.charcoal,
      ),
      displayMedium: GoogleFonts.fraunces(
        fontSize: 44,
        height: 1.05,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppColors.charcoal,
      ),
      displaySmall: GoogleFonts.fraunces(
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: AppColors.charcoal,
      ),
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 30,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 26,
        height: 1.18,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        height: 1.55,
        color: AppColors.charcoal,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        height: 1.55,
        color: AppColors.charcoal,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12.5,
        height: 1.5,
        color: AppColors.charcoalSoft,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.charcoal,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.charcoalSoft,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: AppColors.charcoalSoft,
      ),
    );
  }
}
