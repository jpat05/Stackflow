import '../../domain/entities/loan.dart';
import '../../domain/repositories/loans_repository.dart';
import '../datasources/fake_loans_data_source.dart';

class FakeLoansRepository implements LoansRepository {
  const FakeLoansRepository(this._dataSource);

  final FakeLoansDataSource _dataSource;

  @override
  Future<List<Loan>> getLoans({int? userId}) =>
      _dataSource.getLoans(userId: userId);

  @override
  Future<Loan> getLoanDetails(int loanId) => _dataSource.getLoanDetails(loanId);

  @override
  Future<Loan> registerLoan({
    required int copyId,
    required int userId,
    required int issuedBy,
    String? notes,
  }) => _dataSource.registerLoan(
    copyId: copyId,
    userId: userId,
    issuedBy: issuedBy,
    notes: notes,
  );

  @override
  Future<Loan> returnLoan({
    required int loanId,
    required int receivedBy,
    String? notes,
  }) => _dataSource.returnLoan(
    loanId: loanId,
    receivedBy: receivedBy,
    notes: notes,
  );

  @override
  Future<Loan> renewLoan(int loanId) => _dataSource.renewLoan(loanId);

  @override
  Future<List<LoanMember>> getMembers() => _dataSource.getMembers();
}
