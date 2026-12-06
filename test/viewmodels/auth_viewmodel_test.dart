import 'package:flutter_test/flutter_test.dart';

import 'package:stackflow/features/auth/data/datasources/fake_auth_datasource.dart';
import 'package:stackflow/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:stackflow/features/auth/domain/entities/app_user.dart';
import 'package:stackflow/features/auth/presentation/viewmodels/auth_viewmodel.dart';

void main() {
  AuthViewModel buildViewModel() =>
      AuthViewModel(const FakeAuthRepository(FakeAuthDataSource()));

  group('AuthViewModel', () {
    test('inicia sesión con credenciales válidas como miembro', () async {
      final viewModel = buildViewModel();

      final result = await viewModel.signIn(
        email: 'lector@demo.com',
        password: '12345678',
      );

      expect(result, isTrue);
      expect(viewModel.isAuthenticated, isTrue);
      expect(viewModel.user?.role, UserRole.member);
      expect(viewModel.user?.fullName, 'Lector');
    });

    test('asigna el rol según el correo', () async {
      final admin = buildViewModel();
      final librarian = buildViewModel();

      await admin.signIn(email: 'admin@demo.com', password: '12345678');
      await librarian.signIn(email: 'librarian@demo.com', password: '12345678');

      expect(admin.user?.role, UserRole.admin);
      expect(librarian.user?.role, UserRole.librarian);
    });

    test(
      'muestra un mensaje en español si falla el inicio de sesión',
      () async {
        final viewModel = buildViewModel();

        final result = await viewModel.signIn(
          email: 'persona@error.dev',
          password: '12345678',
        );

        expect(result, isFalse);
        expect(viewModel.isAuthenticated, isFalse);
        expect(
          viewModel.errorMessage,
          'No pudimos verificar esas credenciales. Inténtalo de nuevo.',
        );
      },
    );

    test('cerrar sesión elimina al usuario actual', () async {
      final viewModel = buildViewModel();
      await viewModel.signIn(email: 'lector@demo.com', password: '12345678');

      await viewModel.signOut();

      expect(viewModel.isAuthenticated, isFalse);
      expect(viewModel.user, isNull);
    });
  });
}
