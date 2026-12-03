import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/feature_placeholder.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.bookId});

  final int bookId;

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholder(
      eyebrow: 'Book #$bookId',
      title: 'Book details',
      description:
          'Cover, metadata, description and copy availability for this title '
          'will be presented here.',
      icon: Icons.auto_stories_rounded,
      actions: [
        AppButton(
          label: 'Back to catalog',
          variant: AppButtonVariant.secondary,
          icon: Icons.arrow_back_rounded,
          onPressed: () => context.go('/books'),
        ),
      ],
    );
  }
}
