import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_view.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/auth_scaffold.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final viewModel = context.read<AuthViewModel>();
    final success = await viewModel.signUp(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (success && mounted) {
      context.go('/home');
    }
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Ingresa tu nombre completo.';
    if (name.length < 2) return 'Ingresa tu nombre completo.';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Ingresa tu correo electrónico.';

    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(email)) {
      return 'Ingresa un correo electrónico válido.';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Elige una contraseña.';
    if (password.length < 12) {
      return 'Usa al menos 12 caracteres.';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    final confirmation = value ?? '';
    if (confirmation.isEmpty) return 'Confirma tu contraseña.';
    if (confirmation != _passwordController.text) {
      return 'Las contraseñas no coinciden.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      eyebrow: 'Únete a Stackflow',
      title: 'Crea tu cuenta',
      subtitle:
          'Crea una cuenta de miembro para pedir libros y seguir tus lecturas.',
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Nombre completo',
              hint: 'Ada Lovelace',
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.badge_outlined,
              autofillHints: const [AutofillHints.name],
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Correo',
              hint: 'tu@biblioteca.org',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.alternate_email_rounded,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Contraseña',
              hint: 'Al menos 12 caracteres',
              controller: _passwordController,
              obscureText: true,
              textInputAction: TextInputAction.next,
              helperText: 'Usa al menos 12 caracteres.',
              prefixIcon: Icons.lock_outline_rounded,
              autofillHints: const [AutofillHints.newPassword],
              validator: _validatePassword,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Confirmar contraseña',
              hint: 'Repite tu contraseña',
              controller: _confirmationController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.lock_reset_rounded,
              validator: _validateConfirmation,
              onFieldSubmitted: (_) => _submit(),
            ),
            Consumer<AuthViewModel>(
              builder: (context, auth, _) {
                final message = auth.errorMessage;
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: message == null
                      ? const SizedBox.shrink(key: ValueKey('no-error'))
                      : Padding(
                          key: ValueKey(message),
                          padding: const EdgeInsets.only(top: 16),
                          child: InlineError(message: message),
                        ),
                );
              },
            ),
            const SizedBox(height: 24),
            Consumer<AuthViewModel>(
              builder: (context, auth, _) => AppButton(
                label: 'Crear cuenta',
                icon: Icons.arrow_forward_rounded,
                expanded: true,
                isLoading: auth.isLoading,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '¿Ya tienes una cuenta?',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextButton(
            onPressed: () => context.go('/sign-in'),
            child: const Text('Iniciar sesión'),
          ),
        ],
      ),
    );
  }
}
