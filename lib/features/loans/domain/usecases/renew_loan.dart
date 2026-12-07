import '../entities/loan.dart';
import '../repositories/loans_repository.dart';

class RenewLoan {
  const RenewLoan(this._repository);

  final LoansRepository _repository;

  Future<Loan> call(int loanId) => _repository.renewLoan(loanId);
}
