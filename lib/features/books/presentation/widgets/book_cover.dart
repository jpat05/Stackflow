import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/book.dart';

/// Portada generada para un libro: tela de encuadernación con lomo y filete.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.expanded = false});

  final Book book;
  final bool expanded;

  static const _colors = [
    AppColors.ink,
    Color(0xFF24564F),
    Color(0xFF58395F),
    Color(0xFF8E4A3A),
    Color(0xFF42563A),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[(book.id - 1).abs() % _colors.length];
    final theme = Theme.of(context);

    return AspectRatio(
      aspectRatio: 0.76,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, AppColors.white, 0.08)!,
              Color.lerp(color, AppColors.inkDeep, 0.55)!,
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: expanded ? -60 : -40,
              bottom: expanded ? -60 : -40,
              child: Container(
                width: expanded ? 200 : 120,
                height: expanded ? 200 : 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.brass.withValues(alpha: 0.4),
                    width: 1.4,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                expanded ? 30 : 18,
                expanded ? 28 : 16,
                expanded ? 24 : 14,
                expanded ? 26 : 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: expanded ? 36 : 24,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.brass,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    book.title,
                    maxLines: expanded ? 5 : 4,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.white,
                      fontSize: expanded ? 27 : 17,
                      height: 1.1,
                    ),
                  ),
                  if (book.publishedYear != null) ...[
                    SizedBox(height: expanded ? 12 : 7),
                    Text(
                      '${book.publishedYear}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: expanded ? 8 : 6,
                color: AppColors.white.withValues(alpha: 0.13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
