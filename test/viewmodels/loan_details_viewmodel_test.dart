import 'package:flutter_test/flutter_test.dart';

import 'package:stackflow/features/auth/domain/entities/app_user.dart';
import 'package:stackflow/features/books/data/datasources/fake_books_data_source.dart';
import 'package:stackflow/features/books/data/repositories/fake_books_repository.dart';
import 'package:stackflow/features/books/domain/usecases/get_book_details.dart';
import 'package:stackflow/features/books/domain/usecases/get_copy.dart';
import 'package:stackflow/features/loans/data/datasources/fake_loans_data_source.dart';
import 'package:stackflow/features/loans/data/repositories/fake_loans_repository.dart';
import 'package:stackflow/features/loans/domain/usecases/get_loan_details.dart';
import 'package:stackflow/features/loans/domain/usecases/get_members.dart';
import 'package:stackflow/features/loans/domain/usecases/renew_loan.dart';
import 'package:stackflow/features/loans/domain/usecases/return_loan.dart';
import 'package:stackflow/features/loans/presentation/viewmodels/loan_details_viewmodel.dart';

AppUser buildUser({required int id, required UserRole role}) => AppUser(
  id: id,
  email: 'demo@stackflow.com',
  fullName: 'Demo',
  role: role,
  status: UserStatus.active,
);

LoanDetailsViewModel buildViewModel({
  required int loanId,
  required AppUser viewer,
}) {
  final booksDataSource = FakeBooksDataSource();
  final booksRepository = FakeBooksRepository(booksDataSource);
  final loansRepository = FakeLoansRepository(
    FakeLoansDataSource(booksDataSource),
  );
  return LoanDetailsViewModel(
    GetLoanDetails(loansRepository),
    GetCopy(booksRepository),
    GetBookDetails(booksRepository),
    GetMembers(loansRepository),
    ReturnLoan(loansRepository),
    RenewLoan(loansRepository),
    loanId,
    viewer,
  );
}

void main() {
  group('LoanDetailsViewModel', () {
    test('renueva un préstamo activo y extiende su vencimiento', () async {
      final user = buildUser(id: 1, role: UserRole.member);
      final viewModel = buildViewModel(loanId: 1, viewer: user);
      await viewModel.load();

      expect(viewModel.state, LoanDetailsLoadState.data);
      expect(viewModel.canRenew(user), isTrue);
      final dueBefore = viewModel.loan!.dueAt;

      final renewed = await viewModel.renewLoan(user);

      expect(renewed, isTrue);
      expect(viewModel.loan!.renewalsCount, 1);
      expect(viewModel.loan!.dueAt, dueBefore.add(const Duration(days: 7)));
      expect(viewModel.errorMessage, isNull);
    });

    test('no renueva un préstamo vencido', () async {
      final user = buildUser(id: 2, role: UserRole.member);
      final viewModel = buildViewModel(loanId: 2, viewer: user);
      await viewModel.load();

      expect(viewModel.state, LoanDetailsLoadState.data);
      expect(viewModel.canRenew(user), isFalse);

      final renewed = await viewModel.renewLoan(user);

      expect(renewed, isFalse);
      expect(viewModel.loan!.renewalsCount, 1);
    });
  });
}
