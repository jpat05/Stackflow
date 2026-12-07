import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../books/domain/entities/book.dart';
import '../../../books/domain/entities/book_copy.dart';
import '../../../books/domain/usecases/get_book_details.dart';
import '../../../books/domain/usecases/get_copy.dart';
import '../../domain/entities/loan.dart';
import '../../domain/usecases/get_loan_details.dart';
import '../../domain/usecases/get_members.dart';
import '../../domain/usecases/renew_loan.dart';
import '../../domain/usecases/return_loan.dart';

enum LoanDetailsLoadState { initial, loading, data, error }

class LoanDetailsViewModel extends ChangeNotifier {
  LoanDetailsViewModel(
    this._getLoanDetails,
    this._getCopy,
    this._getBookDetails,
    this._getMembers,
    this._returnLoan,
    this._renewLoan,
    this.loanId,
    this.viewer,
  );

  final GetLoanDetails _getLoanDetails;
  final GetCopy _getCopy;
  final GetBookDetails _getBookDetails;
  final GetMembers _getMembers;
  final ReturnLoan _returnLoan;
  final RenewLoan _renewLoan;
  final int loanId;
  final AppUser viewer;

  LoanDetailsLoadState _state = LoanDetailsLoadState.initial;
  Loan? _loan;
  Book? _book;
  BookCopy? _copy;
  String? _memberName;
  String? _errorMessage;
  bool _isReturning = false;
  bool _isRenewing = false;

  LoanDetailsLoadState get state => _state;
  Loan? get loan => _loan;
  Book? get book => _book;
  BookCopy? get copy => _copy;
  String? get memberName => _memberName;
  String? get errorMessage => _errorMessage;
  bool get isReturning => _isReturning;
  bool get isRenewing => _isRenewing;

  bool canReturn(AppUser? user) {
    final loan = _loan;
    if (user == null || loan == null || loan.status != LoanStatus.active) {
      return false;
    }
    return user.role.isLibrarianOrAdmin || loan.userId == user.id;
  }

  bool canRenew(AppUser? user) {
    final loan = _loan;
    if (user == null || loan == null || loan.status != LoanStatus.active) {
      return false;
    }
    if (loan.isOverdue) return false;
    return user.role.isLibrarianOrAdmin || loan.userId == user.id;
  }

  Future<void> load() async {
    _state = LoanDetailsLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final loan = await _getLoanDetails(loanId);
      if (!viewer.role.isLibrarianOrAdmin && loan.userId != viewer.id) {
        throw const AppException('No tienes permiso para ver este préstamo.');
      }
      final copy = await _getCopy(loan.copyId);
      final book = await _getBookDetails(copy.bookId);
      _loan = loan;
      _copy = copy;
      _book = book;
      if (viewer.role.isLibrarianOrAdmin) {
        final members = await _getMembers();
        final memberIndex = members.indexWhere(
          (member) => member.id == loan.userId,
        );
        _memberName = memberIndex < 0 ? null : members[memberIndex].fullName;
      } else {
        _memberName = viewer.fullName;
      }
      _state = LoanDetailsLoadState.data;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = LoanDetailsLoadState.error;
    }
    notifyListeners();
  }

  Future<bool> returnLoan(AppUser user, {String? notes}) async {
    if (_isReturning || !canReturn(user)) return false;
    _isReturning = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _loan = await _returnLoan(
        loanId: loanId,
        receivedBy: user.id,
        notes: notes,
      );
      _copy = await _getCopy(_loan!.copyId);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      return false;
    } finally {
      _isReturning = false;
      notifyListeners();
    }
  }

  Future<bool> renewLoan(AppUser user) async {
    if (_isRenewing || !canRenew(user)) return false;
    _isRenewing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _loan = await _renewLoan(loanId);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      return false;
    } finally {
      _isRenewing = false;
      notifyListeners();
    }
  }
}
