import '../entities/loan.dart';
import '../repositories/loans_repository.dart';

class GetMembers {
  const GetMembers(this._repository);

  final LoansRepository _repository;

  Future<List<LoanMember>> call() => _repository.getMembers();
}
