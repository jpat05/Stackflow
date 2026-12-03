import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/feature_placeholder.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholder(
      eyebrow: 'Master · Catalog',
      title: 'Books',
      description:
          'The catalog grid, search and copy availability will live here. '
          'Open a sample book to see parameterised navigation in action.',
      icon: Icons.menu_book_rounded,
      actions: [
        AppButton(
          label: 'Open a sample book',
          icon: Icons.arrow_forward_rounded,
          onPressed: () => context.go('/books/1'),
        ),
      ],
    );
  }
}
