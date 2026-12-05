import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Logotipo de Stackflow, válido sobre superficies claras y oscuras.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.onDark = false, this.showLabel = true});

  final bool onDark;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final foreground = onDark ? AppColors.white : AppColors.slate;
    final markColor = onDark ? AppColors.brass : AppColors.ink;
    final markForeground = onDark ? AppColors.inkDeep : AppColors.white;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: markColor,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.local_library_rounded,
            size: 21,
            color: markForeground,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 12),
          Text(
            'Stackflow',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: foreground,
              fontSize: 24,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ],
    );
  }
}
