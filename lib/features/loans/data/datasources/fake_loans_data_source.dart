import '../../../../core/errors/app_exception.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../books/data/datasources/fake_books_data_source.dart';
import '../../../books/domain/entities/book_copy.dart';
import '../../domain/entities/loan.dart';

class FakeLoansDataSource {
  FakeLoansDataSource(this._booksDataSource) {
    final now = DateTime.now();
    _loans.addAll([
      Loan(
        id: 1,
        copyId: 102,
        userId: 1,
        status: LoanStatus.active,
        borrowedAt: now.subtract(const Duration(days: 8)),
        dueAt: now.add(const Duration(days: 6)),
        renewalsCount: 0,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 8)),
        issuedBy: 2,
      ),
      Loan(
        id: 2,
        copyId: 301,
        userId: 2,
        status: LoanStatus.active,
        borrowedAt: now.subtract(const Duration(days: 24)),
        dueAt: now.subtract(const Duration(days: 3)),
        renewalsCount: 1,
        createdAt: now.subtract(const Duration(days: 24)),
        updatedAt: now.subtract(const Duration(days: 10)),
        issuedBy: 2,
      ),
      Loan(
        id: 3,
        copyId: 201,
        userId: 1,
        status: LoanStatus.returned,
        borrowedAt: now.subtract(const Duration(days: 45)),
        dueAt: now.subtract(const Duration(days: 31)),
        returnedAt: now.subtract(const Duration(days: 33)),
        renewalsCount: 0,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now.subtract(const Duration(days: 33)),
        issuedBy: 2,
        receivedBy: 2,
      ),
    ]);
  }

  final FakeBooksDataSource _booksDataSource;
  final List<Loan> _loans = [];
  int _nextLoanId = 4;

  static const _delay = Duration(milliseconds: 300);
  static const _members = [
    LoanMember(id: 1, fullName: 'Alex Morgan', status: UserStatus.active),
    LoanMember(id: 2, fullName: 'Jordan Lee', status: UserStatus.active),
    LoanMember(id: 3, fullName: 'Sam Rivera', status: UserStatus.active),
  ];

  Future<List<Loan>> getLoans({int? userId}) async {
    await Future<void>.delayed(_delay);
    final loans = userId == null
        ? _loans
        : _loans.where((loan) => loan.userId == userId);
    return List.unmodifiable(
      loans.toList()..sort((a, b) => b.borrowedAt.compareTo(a.borrowedAt)),
    );
  }

  Future<Loan> getLoanDetails(int loanId) async {
    await Future<void>.delayed(_delay);
    return _findLoan(loanId);
  }

  Future<Loan> registerLoan({
    required int copyId,
    required int userId,
    required int issuedBy,
    String? notes,
  }) async {
    await Future<void>.delayed(_delay);
    if (!_members.any((member) => member.id == userId)) {
      throw const AppException('No se pudo encontrar el miembro seleccionado.');
    }
    await _booksDataSource.reserveCopy(copyId);

    final now = DateTime.now();
    final loan = Loan(
      id: _nextLoanId++,
      copyId: copyId,
      userId: userId,
      status: LoanStatus.active,
      borrowedAt: now,
      dueAt: now.add(const Duration(days: 14)),
      renewalsCount: 0,
      createdAt: now,
      updatedAt: now,
      issuedBy: issuedBy,
      notes: notes,
    );
    _loans.add(loan);
    return loan;
  }

  Future<Loan> returnLoan({
    required int loanId,
    required int receivedBy,
    String? notes,
  }) async {
    await Future<void>.delayed(_delay);
    final current = _findLoan(loanId);
    if (current.status == LoanStatus.returned) {
      throw const AppException('Este préstamo ya fue devuelto.');
    }

    final now = DateTime.now();
    final returned = Loan(
      id: current.id,
      copyId: current.copyId,
      userId: current.userId,
      status: LoanStatus.returned,
      borrowedAt: current.borrowedAt,
      dueAt: current.dueAt,
      returnedAt: now,
      renewalsCount: current.renewalsCount,
      createdAt: current.createdAt,
      updatedAt: now,
      issuedBy: current.issuedBy,
      receivedBy: receivedBy,
      notes: notes?.trim().isNotEmpty == true ? notes : current.notes,
    );
    await _booksDataSource.updateCopyStatus(
      current.copyId,
      CopyStatus.available,
    );
    _replaceLoan(returned);
    return returned;
  }

  Future<Loan> renewLoan(int loanId) async {
    await Future<void>.delayed(_delay);
    final current = _findLoan(loanId);
    if (current.status != LoanStatus.active) {
      throw const AppException('Solo los préstamos activos pueden renovarse.');
    }
    if (current.isOverdue) {
      throw const AppException('No se puede renovar un préstamo vencido.');
    }
    if (current.renewalsCount >= 2) {
      throw const AppException(
        'Este préstamo alcanzó el máximo de renovaciones.',
      );
    }

    final now = DateTime.now();
    final renewed = Loan(
      id: current.id,
      copyId: current.copyId,
      userId: current.userId,
      status: current.status,
      borrowedAt: current.borrowedAt,
      dueAt: current.dueAt.add(const Duration(days: 7)),
      renewalsCount: current.renewalsCount + 1,
      createdAt: current.createdAt,
      updatedAt: now,
      issuedBy: current.issuedBy,
      receivedBy: current.receivedBy,
      notes: current.notes,
    );
    _replaceLoan(renewed);
    return renewed;
  }

  Future<List<LoanMember>> getMembers() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return _members;
  }

  Loan _findLoan(int loanId) {
    for (final loan in _loans) {
      if (loan.id == loanId) return loan;
    }
    throw const AppException('No se pudo encontrar este préstamo.');
  }

  void _replaceLoan(Loan replacement) {
    final index = _loans.indexWhere((loan) => loan.id == replacement.id);
    if (index < 0) {
      throw const AppException('No se pudo encontrar este préstamo.');
    }
    _loans[index] = replacement;
  }
}
