import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../domain/entities/loan.dart';
import '../viewmodels/loan_details_viewmodel.dart';
import '../viewmodels/loans_viewmodel.dart';

class LoanDetailsScreen extends StatelessWidget {
  const LoanDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LoanDetailsViewModel>();
    final user = context.watch<AuthViewModel>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalles del préstamo')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (viewModel.state) {
              LoanDetailsLoadState.initial || LoanDetailsLoadState.loading =>
                const Center(child: CircularProgressIndicator()),
              LoanDetailsLoadState.error => ErrorView(
                message:
                    viewModel.errorMessage ??
                    'No se pudieron cargar los detalles del préstamo.',
                onRetry: viewModel.load,
              ),
              LoanDetailsLoadState.data => _LoanDetailsContent(
                viewModel: viewModel,
                user: user,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _LoanDetailsContent extends StatelessWidget {
  const _LoanDetailsContent({required this.viewModel, required this.user});

  final LoanDetailsViewModel viewModel;
  final AppUser? user;

  Future<void> _confirmReturn(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Devolver este ejemplar?'),
        content: const Text(
          'Esto cerrará el préstamo activo y marcará el ejemplar como disponible nuevamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar devolución'),
          ),
        ],
      ),
    );
    if (confirmed != true || user == null || !context.mounted) return;
    final returned = await viewModel.returnLoan(user!);
    if (!returned || !context.mounted) return;
    final loansViewModel = context.read<LoansViewModel>();
    await loansViewModel.loadLoans(user);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ejemplar devuelto correctamente.')),
    );
  }

  Future<void> _renew(BuildContext context) async {
    if (user == null) return;
    final renewed = await viewModel.renewLoan(user!);
    if (!renewed || !context.mounted) return;
    final loansViewModel = context.read<LoansViewModel>();
    await loansViewModel.loadLoans(user);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Préstamo renovado correctamente.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loan = viewModel.loan!;
    final book = viewModel.book!;
    final copy = viewModel.copy!;
    final isOverdue = loan.isOverdue;
    final statusColor = loan.status == LoanStatus.returned
        ? AppColors.charcoalSoft
        : isOverdue
        ? AppColors.danger
        : AppColors.success;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(book.title, style: Theme.of(context).textTheme.headlineMedium),
        if (book.subtitle != null) ...[
          const SizedBox(height: 4),
          Text(book.subtitle!, style: Theme.of(context).textTheme.bodyLarge),
        ],
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Préstamo #${loan.id}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  StatusChip(
                    label: isOverdue ? 'Vencido' : loan.status.label,
                    color: statusColor,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _DetailLine(
                icon: Icons.qr_code_2_rounded,
                label: 'Ejemplar',
                value: copy.barcode,
              ),
              _DetailLine(
                icon: Icons.person_outline_rounded,
                label: 'Miembro',
                value: viewModel.memberName ?? 'Miembro #${loan.userId}',
              ),
              _DetailLine(
                icon: Icons.calendar_today_outlined,
                label: 'Prestado',
                value: formatShortDate(loan.borrowedAt),
              ),
              _DetailLine(
                icon: Icons.event_outlined,
                label: 'Fecha de vencimiento',
                value: formatShortDate(loan.dueAt),
                valueColor: isOverdue ? AppColors.danger : null,
              ),
              if (loan.returnedAt != null)
                _DetailLine(
                  icon: Icons.assignment_turned_in_outlined,
                  label: 'Devuelto',
                  value: formatShortDate(loan.returnedAt!),
                ),
              _DetailLine(
                icon: Icons.autorenew_rounded,
                label: 'Renovaciones',
                value: '${loan.renewalsCount}',
              ),
              if (loan.notes?.isNotEmpty == true)
                _DetailLine(
                  icon: Icons.notes_rounded,
                  label: 'Notas',
                  value: loan.notes!,
                ),
            ],
          ),
        ),
        if (viewModel.errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            viewModel.errorMessage!,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.danger),
          ),
        ],
        if (viewModel.canReturn(user)) ...[
          const SizedBox(height: 16),
          AppButton(
            label: 'Devolver ejemplar',
            icon: Icons.assignment_return_rounded,
            variant: AppButtonVariant.primary,
            expanded: true,
            isLoading: viewModel.isReturning,
            onPressed: () => _confirmReturn(context),
          ),
        ],
        if (viewModel.canRenew(user)) ...[
          const SizedBox(height: 12),
          AppButton(
            label: 'Renovar préstamo',
            icon: Icons.autorenew_rounded,
            variant: AppButtonVariant.secondary,
            expanded: true,
            isLoading: viewModel.isRenewing,
            onPressed: () => _renew(context),
          ),
        ],
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => context.go('/loans'),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Volver a préstamos'),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColors.forest),
          const SizedBox(width: 12),
          SizedBox(
            width: 82,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: valueColor,
                fontWeight: valueColor == null ? null : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
