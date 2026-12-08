import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/book.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.expanded = false});

  final Book book;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final coverUrl = book.coverUrl?.trim();

    return AspectRatio(
      aspectRatio: 0.76,
      child: coverUrl == null || coverUrl.isEmpty
          ? _CoverFallback(book: book, expanded: expanded)
          : Image.network(
              coverUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: book.title,
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }
                return _CoverFallback(book: book, expanded: expanded);
              },
              errorBuilder: (context, error, stackTrace) {
                return _CoverFallback(book: book, expanded: expanded);
              },
            ),
    );
  }
}

/// Generated cover used when a book has no cover URL, while its remote image is
/// loading, or when that image fails to load.
class _CoverFallback extends StatelessWidget {
  const _CoverFallback({required this.book, required this.expanded});

  final Book book;
  final bool expanded;

  static const _colors = [
    AppColors.forest,
    Color(0xFF766044),
    Color(0xFF4A5363),
    Color(0xFF8A503E),
    Color(0xFF536B57),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[(book.id - 1).abs() % _colors.length];
    final titleStyle = expanded
        ? Theme.of(context).textTheme.headlineSmall
        : Theme.of(context).textTheme.titleMedium;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, AppColors.charcoal, 0.62)!],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -34,
            top: -34,
            child: Container(
              width: expanded ? 150 : 100,
              height: expanded ? 150 : 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.ochre.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(expanded ? 24 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STACKFLOW  ·  EDICIONES',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.ochreSoft,
                    fontSize: expanded ? 10 : 8,
                    letterSpacing: 1.1,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.auto_stories_rounded,
                  color: AppColors.ivory.withValues(alpha: 0.72),
                  size: expanded ? 32 : 22,
                ),
                SizedBox(height: expanded ? 14 : 8),
                Text(
                  book.title,
                  maxLines: expanded ? 5 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle?.copyWith(
                    color: AppColors.ivory,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                  ),
                ),
                if (book.publishedYear != null) ...[
                  SizedBox(height: expanded ? 12 : 7),
                  Text(
                    '${book.publishedYear}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.ivory.withValues(alpha: 0.72),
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
              width: 5,
              color: AppColors.ivory.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}
