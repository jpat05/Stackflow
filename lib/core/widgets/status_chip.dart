import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Píldora semántica para roles, estados de ejemplares y de préstamos.
///
/// Sin [icon] muestra un punto de color, que basta para reconocer el estado.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 13, color: color)
          else
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tonos de conveniencia para mantener coherentes los colores de estado.
abstract final class StatusTones {
  static const available = AppColors.success;
  static const onLoan = AppColors.info;
  static const overdue = AppColors.danger;
  static const returned = AppColors.slateSoft;
  static const maintenance = AppColors.warning;
  static const neutral = AppColors.ink;
}
