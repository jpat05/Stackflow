import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The Stackflow wordmark, usable on light and dark surfaces.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.onDark = false, this.showLabel = true});

  final bool onDark;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final foreground = onDark ? AppColors.ivory : AppColors.charcoal;
    final markColor = onDark ? AppColors.ochre : AppColors.forest;
    final markForeground = onDark ? AppColors.forest : AppColors.ivory;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: markColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.local_library_rounded,
            size: 20,
            color: markForeground,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 12),
          Text(
            'Stackflow',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ],
    );
  }
}
