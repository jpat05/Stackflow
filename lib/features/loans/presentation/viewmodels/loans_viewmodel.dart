import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../books/domain/entities/book.dart';
import '../../../books/domain/entities/book_copy.dart';
import '../../domain/entities/loan.dart';
import '../../domain/usecases/get_loans.dart';
import '../../domain/usecases/get_members.dart';
import '../../domain/usecases/return_loan.dart';
import '../../../books/domain/usecases/get_books.dart';
import '../../../books/domain/usecases/get_copy.dart';

enum LoansLoadState { initial, loading, data, error }

enum LoansFilter { active, overdue, all }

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
  LoansViewModel({
    required this._getLoans,
    required this._getBooks,
    required this._getCopy,
    required this._getMembers,
    required this._returnLoan,
  });

  final GetLoans _getLoans;
  final GetBooks _getBooks;
  final GetCopy _getCopy;
  final GetMembers _getMembers;
  final ReturnLoan _returnLoan;

  LoansLoadState _state = LoansLoadState.initial;
  LoansFilter _filter = LoansFilter.active;
  List<LoanListItem> _items = const [];
  List<LoanMember> _members = const [];
  int? _memberFilter;
  String? _errorMessage;
  String? _loadedScope;
  int _loadGeneration = 0;

  LoansLoadState get state => _state;
  LoansFilter get filter => _filter;
  String? get errorMessage => _errorMessage;
  List<LoanListItem> get allItems => List.unmodifiable(_items);
  List<LoanMember> get members => List.unmodifiable(_members);
  int? get memberFilter => _memberFilter;
  List<LoanListItem> get activeItems => List.unmodifiable(
    _items.where((item) => item.loan.status == LoanStatus.active),
  );
  List<LoanListItem> get overdueItems =>
      List.unmodifiable(_items.where((item) => item.loan.isOverdue));
  List<LoanListItem> get items {
    if (_filter == LoansFilter.all) return List.unmodifiable(_items);
    if (_filter == LoansFilter.overdue) return overdueItems;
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
      _members = const [];
      _memberFilter = null;
      _errorMessage = null;
      _state = LoansLoadState.data;
      notifyListeners();
      return;
    }

    final isStaff = user.role.isLibrarianOrAdmin;
    if (!isStaff) _memberFilter = null;

    _state = LoansLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final loans = await _getLoans(userId: isStaff ? _memberFilter : user.id);
      final books = await _getBooks();
      final booksById = {for (final book in books) book.id: book};
      final members = isStaff ? await _getMembers() : const <LoanMember>[];
      final membersById = {for (final member in members) member.id: member};
      final copiesById = <int, BookCopy>{};
      for (final bookId in loans.map((loan) => loan.copyId).toSet()) {
        final copy = await _getCopy(bookId);
        copiesById[copy.id] = copy;
      }

      if (generation != _loadGeneration) return;
      _members = members;
      _items = [
        for (final loan in loans)
          if (copiesById[loan.copyId] case final copy?)
            if (booksById[copy.bookId] case final book?)
              LoanListItem(
                loan: loan,
                book: book,
                copy: copy,
                memberName:
                    membersById[loan.userId]?.fullName ??
                    (loan.userId == user.id ? user.fullName : 'Miembro'),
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

  Future<void> setMemberFilter(int? memberId, AppUser user) async {
    if (!user.role.isLibrarianOrAdmin || _memberFilter == memberId) return;
    _memberFilter = memberId;
    await loadLoans(user, force: true);
  }

  Future<bool> returnLoan({required int loanId, required AppUser user}) async {
    try {
      await _returnLoan(loanId: loanId, receivedBy: user.id);
      await loadLoans(user, force: true);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      notifyListeners();
      return false;
    }
  }
}
