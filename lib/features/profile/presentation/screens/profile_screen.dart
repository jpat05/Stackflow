import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../viewmodels/profile_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int? _loadedUserId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.watch<AuthViewModel>().user;
    if (_loadedUserId != user?.id) {
      _loadedUserId = user?.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ProfileViewModel>().load(user);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileViewModel = context.watch<ProfileViewModel>();
    final authViewModel = context.watch<AuthViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: switch (profileViewModel.state) {
              ProfileLoadState.initial || ProfileLoadState.loading =>
                const Center(child: CircularProgressIndicator()),
              ProfileLoadState.error => ErrorView(
                message:
                    profileViewModel.errorMessage ??
                    'No se pudo cargar tu perfil.',
                onRetry: () => profileViewModel.load(authViewModel.user),
              ),
              ProfileLoadState.data => ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                children: [
                  const SectionHeader(
                    title: 'Tu cuenta',
                    subtitle: 'Información del perfil y preferencias de la biblioteca.',
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: const EdgeInsets.all(22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.forest,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            profileViewModel.user?.initials ?? 'S',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: AppColors.ivory,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profileViewModel.user?.fullName ?? 'Lector',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                profileViewModel.user?.email ?? '',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  StatusChip(
                                    label:
                                        profileViewModel.user?.role.label ??
                                        'Miembro',
                                    color: AppColors.forest,
                                    icon: Icons.verified_user_outlined,
                                  ),
                                  StatusChip(
                                    label:
                                        profileViewModel.user?.status.label ??
                                        'Activo',
                                    color: AppColors.success,
                                    icon: Icons.circle,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    onTap: () => context.go('/profile/settings'),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.ochre.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: AppColors.forest,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ajustes de la biblioteca',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                profileViewModel.user?.role.isAdmin == true
                                    ? 'Gestiona la política de préstamos y multas'
                                    : 'Consulta la política de préstamos y multas',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.charcoalSoft,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Sesión', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(
                          'Cierra sesión en esta sesión de Stackflow.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Cerrar sesión',
                          variant: AppButtonVariant.secondary,
                          icon: Icons.logout_rounded,
                          expanded: true,
                          isLoading: authViewModel.isLoading,
                          onPressed: () async {
                            final auth = context.read<AuthViewModel>();
                            await auth.signOut();
                            if (context.mounted) context.go('/sign-in');
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}
