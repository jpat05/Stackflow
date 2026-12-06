import 'package:flutter_test/flutter_test.dart';

import 'package:stackflow/features/auth/domain/entities/app_user.dart';
import 'package:stackflow/features/books/data/datasources/fake_books_data_source.dart';
import 'package:stackflow/features/books/data/repositories/fake_books_repository.dart';
import 'package:stackflow/features/books/domain/usecases/get_book_copies.dart';
import 'package:stackflow/features/books/domain/usecases/get_books.dart';
import 'package:stackflow/features/loans/data/datasources/fake_loans_data_source.dart';
import 'package:stackflow/features/loans/data/repositories/fake_loans_repository.dart';
import 'package:stackflow/features/loans/domain/usecases/get_members.dart';
import 'package:stackflow/features/loans/domain/usecases/register_loan.dart';
import 'package:stackflow/features/loans/presentation/viewmodels/loan_registration_viewmodel.dart';

AppUser buildUser(UserRole role) => AppUser(
  id: 1,
  email: 'demo@stackflow.com',
  fullName: 'Demo',
  role: role,
  status: UserStatus.active,
);

LoanRegistrationViewModel buildViewModel(UserRole role) {
  final booksDataSource = FakeBooksDataSource();
  final booksRepository = FakeBooksRepository(booksDataSource);
  final loansRepository = FakeLoansRepository(
    FakeLoansDataSource(booksDataSource),
  );
  return LoanRegistrationViewModel(
    GetBooks(booksRepository),
    GetBookCopies(booksRepository),
    GetMembers(loansRepository),
    RegisterLoan(loansRepository),
    buildUser(role),
  );
}

void main() {
  group('LoanRegistrationViewModel', () {
    test('el bibliotecario puede elegir el miembro', () async {
      final viewModel = buildViewModel(UserRole.librarian);

      expect(viewModel.canChooseMember, isTrue);

      await viewModel.loadOptions();

      expect(viewModel.state, LoanRegistrationState.ready);
      expect(viewModel.members, hasLength(3));
      expect(viewModel.availableCopies, hasLength(4));
    });

    test('el miembro se asigna el préstamo a sí mismo', () async {
      final viewModel = buildViewModel(UserRole.member);

      expect(viewModel.canChooseMember, isFalse);

      await viewModel.loadOptions();
      expect(viewModel.members, isEmpty);

      final registered = await viewModel.registerLoan(copyId: 101);

      expect(registered, isTrue);
      expect(viewModel.state, LoanRegistrationState.done);
      expect(viewModel.createdLoan?.userId, 1);
    });

    test('el personal debe seleccionar un miembro', () async {
      final viewModel = buildViewModel(UserRole.librarian);

      final registered = await viewModel.registerLoan(copyId: 101);

      expect(registered, isFalse);
      expect(
        viewModel.errorMessage,
        'Selecciona un miembro para este préstamo.',
      );
    });

    test('avisa si el ejemplar ya está prestado', () async {
      final viewModel = buildViewModel(UserRole.librarian);

      final registered = await viewModel.registerLoan(copyId: 102, memberId: 1);

      expect(registered, isFalse);
      expect(viewModel.errorMessage, 'Este ejemplar ya no está disponible.');
      expect(viewModel.state, LoanRegistrationState.ready);
    });
  });
}
