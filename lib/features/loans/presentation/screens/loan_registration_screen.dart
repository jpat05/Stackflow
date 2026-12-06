import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../viewmodels/loans_viewmodel.dart';
import '../viewmodels/loan_registration_viewmodel.dart';

class LoanRegistrationScreen extends StatefulWidget {
  const LoanRegistrationScreen({super.key});

  @override
  State<LoanRegistrationScreen> createState() => _LoanRegistrationScreenState();
}

class _LoanRegistrationScreenState extends State<LoanRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  int? _selectedCopyId;
  int? _selectedMemberId;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final viewModel = context.read<LoanRegistrationViewModel>();
    final copyId = _selectedCopyId;
    if (copyId == null) return;
    final success = await viewModel.registerLoan(
      copyId: copyId,
      memberId: _selectedMemberId,
      notes: _notesController.text.trim(),
    );
    if (success && mounted) {
      await context.read<LoansViewModel>().loadLoans(
        context.read<AuthViewModel>().user,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LoanRegistrationViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar un préstamo')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: switch (viewModel.state) {
                LoanRegistrationState.initial ||
                LoanRegistrationState.loading => const Center(
                  child: CircularProgressIndicator(),
                ),
                LoanRegistrationState.error => ErrorView(
                  message:
                      viewModel.errorMessage ??
                      'No se pudieron cargar los ejemplares disponibles.',
                  onRetry: viewModel.loadOptions,
                ),
                LoanRegistrationState.done => _RegistrationSuccess(
                  loanId: viewModel.createdLoan!.id,
                ),
                LoanRegistrationState.ready ||
                LoanRegistrationState.submitting => _buildForm(viewModel),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(LoanRegistrationViewModel viewModel) {
    if (viewModel.availableCopies.isEmpty) {
      return EmptyState(
        title: 'No hay ejemplares disponibles',
        message: 'Todos los ejemplares están prestados o no disponibles. Inténtalo más tarde.',
        icon: Icons.event_busy_outlined,
        action: TextButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Volver a préstamos'),
        ),
      );
    }

    _selectedCopyId ??= viewModel.availableCopies.first.copy.id;
    if (viewModel.canChooseMember && viewModel.members.isNotEmpty) {
      _selectedMemberId ??= viewModel.members.first.id;
    }

    return Form(
      key: _formKey,
      child: ListView(
        children: [
          Text(
            'Elige un ejemplar',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            viewModel.canChooseMember
                ? 'Selecciona un ejemplar disponible y el miembro que lo recibe.'
                : 'Selecciona un ejemplar disponible para pedirlo con tu cuenta.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            initialValue: _selectedCopyId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Ejemplar disponible',
              prefixIcon: Icon(Icons.qr_code_2_rounded),
            ),
            items: [
              for (final option in viewModel.availableCopies)
                DropdownMenuItem(
                  value: option.copy.id,
                  child: Text(
                    '${option.book.title} · ${option.copy.barcode}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: viewModel.state == LoanRegistrationState.submitting
                ? null
                : (value) => setState(() => _selectedCopyId = value),
            validator: (value) =>
                value == null ? 'Selecciona un ejemplar disponible.' : null,
          ),
          if (viewModel.canChooseMember) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _selectedMemberId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Miembro',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              items: [
                for (final member in viewModel.members)
                  DropdownMenuItem(
                    value: member.id,
                    child: Text('${member.fullName} · #${member.id}'),
                  ),
              ],
              onChanged: viewModel.state == LoanRegistrationState.submitting
                  ? null
                  : (value) => setState(() => _selectedMemberId = value),
              validator: (value) =>
                  value == null ? 'Selecciona un miembro.' : null,
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: _notesController,
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
            enabled: viewModel.state != LoanRegistrationState.submitting,
            decoration: const InputDecoration(
              labelText: 'Notas (opcional)',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          if (viewModel.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              viewModel.errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 12),
          AppCard(
            color: AppColors.ivory,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.forest),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'El período de préstamo estándar es de 14 días. La fecha de '
                    'vencimiento se mostrará en los detalles del préstamo.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Confirmar préstamo',
            icon: Icons.check_rounded,
            expanded: true,
            isLoading: viewModel.state == LoanRegistrationState.submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: viewModel.state == LoanRegistrationState.submitting
                ? null
                : () => context.pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }
}

class _RegistrationSuccess extends StatelessWidget {
  const _RegistrationSuccess({required this.loanId});

  final int loanId;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Préstamo registrado',
      message: 'El ejemplar ahora figura como prestado.',
      icon: Icons.task_alt_rounded,
      action: Column(
        children: [
          AppButton(
            label: 'Ver préstamo',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => context.go('/loans/$loanId'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go('/loans'),
            child: const Text('Volver a préstamos'),
          ),
        ],
      ),
    );
  }
}
