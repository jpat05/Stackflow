import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/feature_placeholder.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final isAdmin = user?.role.isAdmin ?? false;

    return FeaturePlaceholder(
      eyebrow: 'Policy · Settings',
      title: 'Library settings',
      description: isAdmin
          ? 'Loan period, renewal limits, fines and hold expiry will be '
                'editable here. Changes will be saved through the admin-only '
                'settings operation.'
          : 'Only administrators can edit library policy. These values will be '
                'shown read-only for members and librarians.',
      icon: Icons.tune_rounded,
      actions: [
        AppButton(
          label: 'Back to profile',
          variant: AppButtonVariant.secondary,
          icon: Icons.arrow_back_rounded,
          onPressed: () => context.go('/profile'),
        ),
      ],
    );
  }
}
