import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/feature_placeholder.dart';

class LoanRegistrationScreen extends StatelessWidget {
  const LoanRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholder(
      eyebrow: 'Transactional · Loans',
      title: 'Register a loan',
      description:
          'Choose a book and an available copy, assign a member when required, '
          'and confirm the loan. The availability check and loading, error and '
          'success states will be built here.',
      icon: Icons.post_add_rounded,
      actions: [
        AppButton(
          label: 'Back to loans',
          variant: AppButtonVariant.secondary,
          icon: Icons.arrow_back_rounded,
          onPressed: () => context.go('/loans'),
        ),
      ],
    );
  }
}
