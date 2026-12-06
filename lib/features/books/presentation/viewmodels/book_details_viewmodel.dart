import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/book_copy.dart';
import '../../domain/usecases/get_book_copies.dart';
import '../../domain/usecases/get_book_details.dart';

enum BookDetailsLoadState { initial, loading, data, error }

class BookDetailsViewModel extends ChangeNotifier {
  BookDetailsViewModel(this._getBookDetails, this._getBookCopies, this.bookId);

  final GetBookDetails _getBookDetails;
  final GetBookCopies _getBookCopies;
  final int bookId;

  BookDetailsLoadState _state = BookDetailsLoadState.initial;
  Book? _book;
  List<BookCopy> _copies = const [];
  String? _errorMessage;

  BookDetailsLoadState get state => _state;
  Book? get book => _book;
  List<BookCopy> get copies => List.unmodifiable(_copies);
  String? get errorMessage => _errorMessage;
  int get availableCopies =>
      _copies.where((copy) => copy.status == CopyStatus.available).length;

  Future<void> load() async {
    _state = BookDetailsLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final bookFuture = _getBookDetails(bookId);
      final copiesFuture = _getBookCopies(bookId);
      _book = await bookFuture;
      _copies = await copiesFuture;
      _state = BookDetailsLoadState.data;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = BookDetailsLoadState.error;
    }
    notifyListeners();
  }
}
