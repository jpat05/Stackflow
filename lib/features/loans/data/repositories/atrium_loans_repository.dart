import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/atrium_api_exception.dart';
import '../../../auth/data/models/user_page_model.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loans_repository.dart';
import '../models/borrow_request_model.dart';
import '../models/loan_model.dart';
import '../models/return_request_model.dart';

class AtriumLoansRepository implements LoansRepository {
  const AtriumLoansRepository(this._dio);

  final Dio _dio;

  static const _pageSize = 100;

  @override
  Future<List<Loan>> getLoans({int? userId}) {
    throw const AppException(
      'Atrium no ofrece un endpoint para consultar el historial de préstamos todavía.',
    );
  }

  @override
  Future<Loan> getLoanDetails(int loanId) => guardAtriumRequest(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.loan(loanId),
    );
    return LoanModel.fromJson(response.data!).toEntity();
  });

  @override
  Future<Loan> registerLoan({
    required int copyId,
    required int userId,
    required int issuedBy,
    String? notes,
  }) => guardAtriumRequest(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.loans,
      data: BorrowRequestModel(
        copyId: copyId,
        userId: userId,
        notes: notes,
      ).toJson(),
    );
    return LoanModel.fromJson(response.data!).toEntity();
  });

  @override
  Future<Loan> returnLoan({
    required int loanId,
    required int receivedBy,
    String? notes,
  }) => guardAtriumRequest(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.returnLoan(loanId),
      data: ReturnRequestModel(notes: notes).toJson(),
    );
    return LoanModel.fromJson(response.data!).toEntity();
  });

  @override
  Future<List<LoanMember>> getMembers() => guardAtriumRequest(() async {
    final members = <LoanMember>[];
    var offset = 0;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.users,
        queryParameters: {'limit': _pageSize, 'offset': offset},
      );
      final page = UserPageModel.fromJson(response.data!)
          .items
          .map((user) => LoanMember(id: user.id, fullName: user.fullName))
          .toList(growable: false);
      members.addAll(page);
      if (page.length < _pageSize) return members;
      offset += page.length;
    }
  });
}
