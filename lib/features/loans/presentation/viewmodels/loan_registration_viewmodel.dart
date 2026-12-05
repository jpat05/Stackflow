import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../books/domain/entities/book.dart';
import '../../../books/domain/entities/book_copy.dart';
import '../../../books/domain/repositories/books_repository.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loans_repository.dart';

enum LoanRegistrationState { initial, loading, ready, submitting, error, done }

@immutable
class AvailableCopyOption {
  const AvailableCopyOption({required this.book, required this.copy});

  final Book book;
  final BookCopy copy;
}

class LoanRegistrationViewModel extends ChangeNotifier {
  LoanRegistrationViewModel(
    this._loansRepository,
    this._booksRepository,
    this.currentUser,
  );

  final LoansRepository _loansRepository;
  final BooksRepository _booksRepository;
  final AppUser currentUser;

  LoanRegistrationState _state = LoanRegistrationState.initial;
  List<AvailableCopyOption> _availableCopies = const [];
  List<LoanMember> _members = const [];
  String? _errorMessage;
  Loan? _createdLoan;

  LoanRegistrationState get state => _state;
  String? get errorMessage => _errorMessage;
  Loan? get createdLoan => _createdLoan;
  List<AvailableCopyOption> get availableCopies =>
      List.unmodifiable(_availableCopies);
  List<LoanMember> get members => List.unmodifiable(_members);
  bool get canChooseMember => currentUser.role.isLibrarianOrAdmin;

  Future<void> loadOptions() async {
    _state = LoanRegistrationState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final books = await _booksRepository.getBooks();
      final options = <AvailableCopyOption>[];
      for (final book in books) {
        final copies = await _booksRepository.getBookCopies(book.id);
        options.addAll(
          copies
              .where((copy) => copy.status == CopyStatus.available)
              .map((copy) => AvailableCopyOption(book: book, copy: copy)),
        );
      }
      _availableCopies = options;
      if (canChooseMember) {
        _members = await _loansRepository.getMembers();
      }
      _state = LoanRegistrationState.ready;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = LoanRegistrationState.error;
    }
    notifyListeners();
  }

  Future<bool> registerLoan({
    required int copyId,
    int? memberId,
    String? notes,
  }) async {
    if (_state == LoanRegistrationState.submitting) return false;
    final selectedMemberId = canChooseMember ? memberId : currentUser.id;
    if (selectedMemberId == null) {
      _errorMessage = 'Selecciona un miembro para este préstamo.';
      notifyListeners();
      return false;
    }

    _state = LoanRegistrationState.submitting;
    _errorMessage = null;
    notifyListeners();

    try {
      _createdLoan = await _loansRepository.registerLoan(
        copyId: copyId,
        userId: selectedMemberId,
        issuedBy: currentUser.id,
        notes: notes,
      );
      _state = LoanRegistrationState.done;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = LoanRegistrationState.ready;
      notifyListeners();
      return false;
    }
  }
}
