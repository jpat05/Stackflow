import '../entities/loan.dart';
import '../repositories/loans_repository.dart';

class RegisterLoan {
  const RegisterLoan(this._repository);

  final LoansRepository _repository;

  Future<Loan> call({
    required int copyId,
    required int userId,
    required int issuedBy,
    String? notes,
  }) => _repository.registerLoan(
    copyId: copyId,
    userId: userId,
    issuedBy: issuedBy,
    notes: notes,
  );
}
