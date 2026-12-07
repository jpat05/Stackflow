import '../entities/loan.dart';

abstract interface class LoansRepository {
  Future<List<Loan>> getLoans({int? userId});

  Future<Loan> getLoanDetails(int loanId);

  Future<Loan> registerLoan({
    required int copyId,
    required int userId,
    required int issuedBy,
    String? notes,
  });

  Future<Loan> returnLoan({
    required int loanId,
    required int receivedBy,
    String? notes,
  });

  Future<Loan> renewLoan(int loanId);

  Future<List<LoanMember>> getMembers();
}
