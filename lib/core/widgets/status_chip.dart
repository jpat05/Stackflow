import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Small semantic pill used for roles, copy states and loan states.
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Convenience tones so status colours stay consistent across features.
abstract final class StatusTones {
  static const available = AppColors.success;
  static const onLoan = AppColors.info;
  static const overdue = AppColors.danger;
  static const returned = AppColors.charcoalSoft;
  static const maintenance = AppColors.warning;
  static const neutral = AppColors.forest;
}
