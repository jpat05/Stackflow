import '../entities/loan.dart';
import '../repositories/loans_repository.dart';

class ReturnLoan {
  const ReturnLoan(this._repository);

  final LoansRepository _repository;

  Future<Loan> call({
    required int loanId,
    required int receivedBy,
    String? notes,
  }) => _repository.returnLoan(
    loanId: loanId,
    receivedBy: receivedBy,
    notes: notes,
  );
}
