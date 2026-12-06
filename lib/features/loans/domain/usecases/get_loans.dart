import '../entities/loan.dart';
import '../repositories/loans_repository.dart';

class GetLoans {
  const GetLoans(this._repository);

  final LoansRepository _repository;

  Future<List<Loan>> call({int? userId}) =>
      _repository.getLoans(userId: userId);
}
