import 'package:flutter_test/flutter_test.dart';

import 'package:stackflow/core/errors/app_exception.dart';
import 'package:stackflow/features/auth/domain/entities/app_user.dart';
import 'package:stackflow/features/books/data/datasources/fake_books_data_source.dart';
import 'package:stackflow/features/books/data/repositories/fake_books_repository.dart';
import 'package:stackflow/features/books/domain/usecases/get_books.dart';
import 'package:stackflow/features/books/domain/usecases/get_copy.dart';
import 'package:stackflow/features/loans/data/datasources/fake_loans_data_source.dart';
import 'package:stackflow/features/loans/data/repositories/fake_loans_repository.dart';
import 'package:stackflow/features/loans/domain/entities/loan.dart';
import 'package:stackflow/features/loans/domain/repositories/loans_repository.dart';
import 'package:stackflow/features/loans/domain/usecases/get_loans.dart';
import 'package:stackflow/features/loans/domain/usecases/get_members.dart';
import 'package:stackflow/features/loans/domain/usecases/return_loan.dart';
import 'package:stackflow/features/loans/presentation/viewmodels/loans_viewmodel.dart';

AppUser buildUser({required int id, required UserRole role}) => AppUser(
  id: id,
  email: 'demo@stackflow.com',
  fullName: 'Demo',
  role: role,
  status: UserStatus.active,
);

LoansViewModel buildViewModel() {
  final booksDataSource = FakeBooksDataSource();
  final booksRepository = FakeBooksRepository(booksDataSource);
  final loansRepository = FakeLoansRepository(
    FakeLoansDataSource(booksDataSource),
  );
  return LoansViewModel(
    getLoans: GetLoans(loansRepository),
    getBooks: GetBooks(booksRepository),
    getCopy: GetCopy(booksRepository),
    getMembers: GetMembers(loansRepository),
    returnLoan: ReturnLoan(loansRepository),
  );
}

class _FailingLoansRepository implements LoansRepository {
  const _FailingLoansRepository();

  @override
  Future<List<Loan>> getLoans({int? userId}) async {
    throw const AppException('No se pudieron cargar los préstamos.');
  }

  @override
  Future<Loan> getLoanDetails(int loanId) => throw UnimplementedError();

  @override
  Future<Loan> registerLoan({
    required int copyId,
    required int userId,
    required int issuedBy,
    String? notes,
  }) => throw UnimplementedError();

  @override
  Future<Loan> returnLoan({
    required int loanId,
    required int receivedBy,
    String? notes,
  }) => throw UnimplementedError();

  @override
  Future<Loan> renewLoan(int loanId) => throw UnimplementedError();

  @override
  Future<List<LoanMember>> getMembers() => throw UnimplementedError();
}

void main() {
  group('LoansViewModel', () {
    test('el bibliotecario ve todos los préstamos', () async {
      final viewModel = buildViewModel();

      await viewModel.loadLoans(buildUser(id: 1, role: UserRole.librarian));

      expect(viewModel.state, LoansLoadState.data);
      expect(viewModel.allItems, hasLength(3));
    });

    test('el miembro solo ve sus propios préstamos', () async {
      final viewModel = buildViewModel();

      await viewModel.loadLoans(buildUser(id: 1, role: UserRole.member));

      expect(viewModel.allItems, hasLength(2));
      expect(viewModel.allItems.every((item) => item.loan.userId == 1), isTrue);
    });

    test('el filtro alterna entre activos, vencidos y todos', () async {
      final viewModel = buildViewModel();
      await viewModel.loadLoans(buildUser(id: 1, role: UserRole.member));

      expect(viewModel.filter, LoansFilter.active);
      expect(viewModel.items, hasLength(1));

      viewModel.setFilter(LoansFilter.overdue);

      expect(viewModel.items, isEmpty);

      viewModel.setFilter(LoansFilter.all);

      expect(viewModel.items, hasLength(2));
    });

    test('el bibliotecario puede ver solo los préstamos vencidos', () async {
      final viewModel = buildViewModel();
      await viewModel.loadLoans(buildUser(id: 1, role: UserRole.librarian));

      viewModel.setFilter(LoansFilter.overdue);

      expect(viewModel.items, hasLength(1));
      expect(viewModel.items.single.loan.id, 2);
      expect(viewModel.items.single.loan.isOverdue, isTrue);
    });

    test('muestra el nombre del miembro de cada préstamo', () async {
      final viewModel = buildViewModel();
      await viewModel.loadLoans(buildUser(id: 1, role: UserRole.librarian));

      final loan1 = viewModel.allItems.firstWhere((item) => item.loan.id == 1);
      final loan2 = viewModel.allItems.firstWhere((item) => item.loan.id == 2);

      expect(loan1.memberName, 'Alex Morgan');
      expect(loan2.memberName, 'Jordan Lee');
    });

    test('el bibliotecario puede filtrar los préstamos por miembro', () async {
      final viewModel = buildViewModel();
      final librarian = buildUser(id: 1, role: UserRole.librarian);
      await viewModel.loadLoans(librarian);

      expect(viewModel.members, hasLength(3));

      await viewModel.setMemberFilter(2, librarian);

      expect(viewModel.allItems, hasLength(1));
      expect(viewModel.allItems.single.loan.userId, 2);
    });

    test('sin usuario la lista queda vacía', () async {
      final viewModel = buildViewModel();

      await viewModel.loadLoans(null);

      expect(viewModel.state, LoansLoadState.data);
      expect(viewModel.items, isEmpty);
    });

    test('guarda el mensaje de error si falla la carga', () async {
      final viewModel = LoansViewModel(
        getLoans: GetLoans(const _FailingLoansRepository()),
        getBooks: GetBooks(FakeBooksRepository(FakeBooksDataSource())),
        getCopy: GetCopy(FakeBooksRepository(FakeBooksDataSource())),
        getMembers: GetMembers(const _FailingLoansRepository()),
        returnLoan: ReturnLoan(const _FailingLoansRepository()),
      );

      await viewModel.loadLoans(buildUser(id: 1, role: UserRole.librarian));

      expect(viewModel.state, LoansLoadState.error);
      expect(viewModel.errorMessage, 'No se pudieron cargar los préstamos.');
    });
  });
}
