import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/feature_placeholder.dart';

class LoansScreen extends StatelessWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholder(
      eyebrow: 'Transactional · Loans',
      title: 'Loans',
      description:
          'Active and returned loans, due dates and returns will be listed '
          'here, filtered by the signed-in member or by the whole library for '
          'librarians.',
      icon: Icons.swap_horiz_rounded,
      actions: [
        AppButton(
          label: 'Register a loan',
          icon: Icons.add_rounded,
          onPressed: () => context.go('/loans/new'),
        ),
      ],
    );
  }
}
