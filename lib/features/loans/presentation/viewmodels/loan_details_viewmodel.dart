import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../books/domain/entities/book.dart';
import '../../../books/domain/entities/book_copy.dart';
import '../../../books/domain/repositories/books_repository.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loans_repository.dart';

enum LoanDetailsLoadState { initial, loading, data, error }

class LoanDetailsViewModel extends ChangeNotifier {
  LoanDetailsViewModel(
    this._loansRepository,
    this._booksRepository,
    this.loanId,
    this.viewer,
  );

  final LoansRepository _loansRepository;
  final BooksRepository _booksRepository;
  final int loanId;
  final AppUser viewer;

  LoanDetailsLoadState _state = LoanDetailsLoadState.initial;
  Loan? _loan;
  Book? _book;
  BookCopy? _copy;
  String? _memberName;
  String? _errorMessage;
  bool _isReturning = false;

  LoanDetailsLoadState get state => _state;
  Loan? get loan => _loan;
  Book? get book => _book;
  BookCopy? get copy => _copy;
  String? get memberName => _memberName;
  String? get errorMessage => _errorMessage;
  bool get isReturning => _isReturning;

  bool canReturn(AppUser? user) {
    final loan = _loan;
    if (user == null || loan == null || loan.status != LoanStatus.active) {
      return false;
    }
    return user.role.isLibrarianOrAdmin || loan.userId == user.id;
  }

  Future<void> load() async {
    _state = LoanDetailsLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final loan = await _loansRepository.getLoanDetails(loanId);
      if (!viewer.role.isLibrarianOrAdmin && loan.userId != viewer.id) {
        throw const AppException(
          'You do not have permission to view this loan.',
        );
      }
      final copy = await _booksRepository.getCopy(loan.copyId);
      final book = await _booksRepository.getBookDetails(copy.bookId);
      // The user directory is administrator-only in Atrium. The loan itself is
      // already available, so a missing directory must not hide it.
      List<LoanMember> members;
      try {
        members = await _loansRepository.getMembers();
      } on AppException {
        members = const [];
      }
      _loan = loan;
      _copy = copy;
      _book = book;
      final memberIndex = members.indexWhere(
        (member) => member.id == loan.userId,
      );
      _memberName = memberIndex < 0 ? null : members[memberIndex].fullName;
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
      _loan = await _loansRepository.returnLoan(
        loanId: loanId,
        receivedBy: user.id,
        notes: notes,
      );
      _copy = await _booksRepository.getCopy(_loan!.copyId);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      return false;
    } finally {
      _isReturning = false;
      notifyListeners();
    }
  }
}
