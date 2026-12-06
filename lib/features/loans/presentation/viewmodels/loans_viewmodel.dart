import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../books/domain/entities/book.dart';
import '../../../books/domain/entities/book_copy.dart';
import '../../../books/domain/repositories/books_repository.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loans_repository.dart';

enum LoansLoadState { initial, loading, data, error }

enum LoansFilter { active, all }

@immutable
class LoanListItem {
  const LoanListItem({
    required this.loan,
    required this.book,
    required this.copy,
    required this.memberName,
  });

  final Loan loan;
  final Book book;
  final BookCopy copy;
  final String memberName;
}

class LoansViewModel extends ChangeNotifier {
  LoansViewModel(this._loansRepository, this._booksRepository);

  final LoansRepository _loansRepository;
  final BooksRepository _booksRepository;

  LoansLoadState _state = LoansLoadState.initial;
  LoansFilter _filter = LoansFilter.active;
  List<LoanListItem> _items = const [];
  String? _errorMessage;
  String? _loadedScope;
  int _loadGeneration = 0;

  LoansLoadState get state => _state;
  LoansFilter get filter => _filter;
  String? get errorMessage => _errorMessage;
  List<LoanListItem> get allItems => List.unmodifiable(_items);
  List<LoanListItem> get activeItems => List.unmodifiable(
    _items.where((item) => item.loan.status == LoanStatus.active),
  );
  List<LoanListItem> get items {
    if (_filter == LoansFilter.all) return List.unmodifiable(_items);
    return activeItems;
  }

  Future<void> loadLoans(AppUser? user, {bool force = true}) async {
    final scope = user == null ? null : '${user.id}:${user.role.name}';
    if (!force &&
        scope == _loadedScope &&
        (_state == LoansLoadState.loading || _state == LoansLoadState.data)) {
      return;
    }

    final generation = ++_loadGeneration;
    _loadedScope = scope;
    if (user == null) {
      _items = const [];
      _errorMessage = null;
      _state = LoansLoadState.data;
      notifyListeners();
      return;
    }

    _state = LoansLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final loans = await _loansRepository.getLoans(
        userId: user.role.isLibrarianOrAdmin == true ? null : user.id,
      );
      final books = await _booksRepository.getBooks();
      final booksById = {for (final book in books) book.id: book};
      // The user directory is administrator-only in Atrium, so a missing list
      // must not hide the loans themselves.
      List<LoanMember> members;
      try {
        members = await _loansRepository.getMembers();
      } on AppException {
        members = const [];
      }
      final membersById = {for (final member in members) member.id: member};
      final copiesById = <int, BookCopy>{};
      for (final bookId in loans.map((loan) => loan.copyId).toSet()) {
        final copy = await _booksRepository.getCopy(bookId);
        copiesById[copy.id] = copy;
      }

      if (generation != _loadGeneration) return;
      _items = [
        for (final loan in loans)
          if (copiesById[loan.copyId] case final copy?)
            if (booksById[copy.bookId] case final book?)
              LoanListItem(
                loan: loan,
                book: book,
                copy: copy,
                memberName: membersById[loan.userId]?.fullName ?? 'Member',
              ),
      ];
      _state = LoansLoadState.data;
    } catch (error) {
      if (generation != _loadGeneration) return;
      _errorMessage = ErrorHandler.messageFor(error);
      _state = LoansLoadState.error;
    }
    notifyListeners();
  }

  void setFilter(LoansFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  Future<bool> returnLoan({required int loanId, required AppUser user}) async {
    try {
      await _loansRepository.returnLoan(loanId: loanId, receivedBy: user.id);
      await loadLoans(user, force: true);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      notifyListeners();
      return false;
    }
  }
}
