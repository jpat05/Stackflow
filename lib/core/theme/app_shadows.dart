import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Sombras suaves teñidas de carbón, en lugar de bordes duros.
abstract final class AppShadows {
  /// Elevación sutil para tarjetas y superficies de contenido.
  static List<BoxShadow> get soft => [
    BoxShadow(
      color: AppColors.charcoal.withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: AppColors.charcoal.withValues(alpha: 0.04),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];

  /// Elevación marcada para elementos flotantes, como la barra de navegación.
  static List<BoxShadow> get floating => [
    BoxShadow(
      color: AppColors.charcoal.withValues(alpha: 0.16),
      blurRadius: 32,
      offset: const Offset(0, 14),
    ),
    BoxShadow(
      color: AppColors.charcoal.withValues(alpha: 0.06),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
}
