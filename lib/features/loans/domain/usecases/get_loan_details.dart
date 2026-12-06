import '../entities/loan.dart';
import '../repositories/loans_repository.dart';

class GetLoanDetails {
  const GetLoanDetails(this._repository);

  final LoansRepository _repository;

  Future<Loan> call(int loanId) => _repository.getLoanDetails(loanId);
}
