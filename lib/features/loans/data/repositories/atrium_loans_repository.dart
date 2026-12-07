import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/atrium_api_exception.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loans_repository.dart';
import '../models/borrow_request_model.dart';
import '../models/loan_model.dart';
import '../models/loan_page_model.dart';
import '../models/member_page_model.dart';
import '../models/return_request_model.dart';

class AtriumLoansRepository implements LoansRepository {
  const AtriumLoansRepository(this._dio);

  final Dio _dio;

  static const _pageSize = 100;

  @override
  Future<List<Loan>> getLoans({int? userId}) => guardAtriumRequest(() async {
    final loans = <Loan>[];
    var offset = 0;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.loans,
        queryParameters: {
          'limit': _pageSize,
          'offset': offset,
          'user_id': ?userId,
        },
      );
      final page = LoanPageModel.fromJson(response.data!);
      loans.addAll(page.items.map((model) => model.toEntity()));
      if (page.items.length < _pageSize) return loans;
      offset += page.items.length;
    }
  });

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
  Future<Loan> renewLoan(int loanId) => guardAtriumRequest(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.renewLoan(loanId),
    );
    return LoanModel.fromJson(response.data!).toEntity();
  });

  @override
  Future<List<LoanMember>> getMembers() => guardAtriumRequest(() async {
    final members = <LoanMember>[];
    var offset = 0;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.members,
        queryParameters: {'limit': _pageSize, 'offset': offset},
      );
      final page = MemberPageModel.fromJson(response.data!).items
          .map((member) => member.toEntity())
          .toList(growable: false);
      members.addAll(page);
      if (page.length < _pageSize) return members;
      offset += page.length;
    }
  });
}
