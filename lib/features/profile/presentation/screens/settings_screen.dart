import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../domain/entities/settings.dart';
import '../viewmodels/settings_viewmodel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, String> _draft = {};

  int? _positiveInteger(String? value, {bool allowZero = false}) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < (allowZero ? 0 : 1)) return null;
    return parsed;
  }

  String? _validateInteger(String? value, {bool allowZero = false}) {
    if (_positiveInteger(value, allowZero: allowZero) == null) {
      return allowZero
          ? 'Ingresa un número entero mayor o igual a cero.'
          : 'Ingresa un número entero mayor que cero.';
    }
    return null;
  }

  Future<void> _save(SettingsViewModel viewModel) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState!.save();
    final current = viewModel.settings;
    final user = context.read<AuthViewModel>().user;
    if (current == null) return;

    final updated = current.copyWith(
      loanPeriodDays: int.parse(_draft['loanPeriodDays']!),
      maxActiveLoans: int.parse(_draft['maxActiveLoans']!),
      maxRenewals: int.parse(_draft['maxRenewals']!),
      renewalPeriodDays: int.parse(_draft['renewalPeriodDays']!),
      finePerDayCents: int.parse(_draft['finePerDayCents']!),
      holdExpiryHours: int.parse(_draft['holdExpiryHours']!),
      currency: _draft['currency']!.trim().toUpperCase(),
    );
    final saved = await viewModel.save(updated, user);
    if (!mounted || !saved) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ajustes de la biblioteca guardados.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();
    final user = context.watch<AuthViewModel>().user;
    final isAdmin = user?.role.isAdmin == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes de la biblioteca')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: switch (viewModel.state) {
              SettingsLoadState.initial || SettingsLoadState.loading =>
                const Center(child: CircularProgressIndicator()),
              SettingsLoadState.error => ErrorView(
                message:
                    viewModel.errorMessage ??
                    'No se pudieron cargar los ajustes de la biblioteca.',
                onRetry: viewModel.load,
              ),
              SettingsLoadState.data || SettingsLoadState.saving =>
                _settingsForm(viewModel, viewModel.settings!, isAdmin),
            },
          ),
        ),
      ),
    );
  }

  Widget _settingsForm(
    SettingsViewModel viewModel,
    Settings settings,
    bool isAdmin,
  ) {
    final isSaving = viewModel.state == SettingsLoadState.saving;
    final formKey = ValueKey(settings.updatedAt);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        SectionHeader(
          title: 'Política de circulación',
          subtitle: isAdmin
              ? 'Los cambios se aplican a los nuevos préstamos de toda la biblioteca.'
              : 'Estos valores los gestiona un administrador de la biblioteca.',
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PolicyField(
                  key: ValueKey('${formKey.value}-loan-period'),
                  label: 'Plazo de préstamo (días)',
                  value: settings.loanPeriodDays,
                  enabled: isAdmin && !isSaving,
                  validator: _validateInteger,
                  onSaved: (value) => _draft['loanPeriodDays'] = value ?? '',
                ),
                _PolicyField(
                  key: ValueKey('${formKey.value}-max-loans'),
                  label: 'Máximo de préstamos activos',
                  value: settings.maxActiveLoans,
                  enabled: isAdmin && !isSaving,
                  validator: _validateInteger,
                  onSaved: (value) => _draft['maxActiveLoans'] = value ?? '',
                ),
                _PolicyField(
                  key: ValueKey('${formKey.value}-max-renewals'),
                  label: 'Máximo de renovaciones',
                  value: settings.maxRenewals,
                  enabled: isAdmin && !isSaving,
                  validator: (value) =>
                      _validateInteger(value, allowZero: true),
                  onSaved: (value) => _draft['maxRenewals'] = value ?? '',
                ),
                _PolicyField(
                  key: ValueKey('${formKey.value}-renewal-period'),
                  label: 'Plazo de renovación (días)',
                  value: settings.renewalPeriodDays,
                  enabled: isAdmin && !isSaving,
                  validator: _validateInteger,
                  onSaved: (value) => _draft['renewalPeriodDays'] = value ?? '',
                ),
                _PolicyField(
                  key: ValueKey('${formKey.value}-fine'),
                  label: 'Multa por día (unidades menores de moneda)',
                  value: settings.finePerDayCents,
                  enabled: isAdmin && !isSaving,
                  validator: (value) =>
                      _validateInteger(value, allowZero: true),
                  onSaved: (value) => _draft['finePerDayCents'] = value ?? '',
                ),
                _PolicyField(
                  key: ValueKey('${formKey.value}-hold-expiry'),
                  label: 'Caducidad de reserva (horas)',
                  value: settings.holdExpiryHours,
                  enabled: isAdmin && !isSaving,
                  validator: _validateInteger,
                  onSaved: (value) => _draft['holdExpiryHours'] = value ?? '',
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: ValueKey('${formKey.value}-currency'),
                  initialValue: settings.currency,
                  enabled: isAdmin && !isSaving,
                  readOnly: !isAdmin,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'Código de moneda',
                    helperText: 'Código de moneda ISO de tres letras.',
                    counterText: '',
                    prefixIcon: Icon(Icons.currency_exchange_rounded),
                  ),
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^[A-Za-z]{3}$').hasMatch(value.trim())) {
                      return 'Ingresa un código de moneda de tres letras.';
                    }
                    return null;
                  },
                  onSaved: (value) =>
                      _draft['currency'] = value?.trim().toUpperCase() ?? '',
                ),
                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    viewModel.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.danger),
                  ),
                ],
                if (isAdmin) ...[
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'Guardar ajustes',
                    icon: Icons.save_outlined,
                    expanded: true,
                    isLoading: isSaving,
                    onPressed: () => _save(viewModel),
                  ),
                ],
              ],
            ),
          ),
        ),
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
                  'Última actualización: ${_formatDate(settings.updatedAt)}. '
                  'Las multas se guardan en unidades menores de moneda (por ejemplo, centavos).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => context.go('/profile'),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Volver al perfil'),
        ),
      ],
    );
  }
}

class _PolicyField extends StatelessWidget {
  const _PolicyField({
    super.key,
    required this.label,
    required this.value,
    required this.enabled,
    required this.validator,
    required this.onSaved,
  });

  final String label;
  final int value;
  final bool enabled;
  final FormFieldValidator<String> validator;
  final FormFieldSetter<String> onSaved;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: '$value',
        enabled: enabled,
        readOnly: !enabled,
        keyboardType: const TextInputType.numberWithOptions(decimal: false),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.tune_rounded),
        ),
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
