import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../domain/entities/book.dart';
import '../../domain/repositories/books_repository.dart';

enum BooksLoadState { initial, loading, data, error }

class BooksViewModel extends ChangeNotifier {
  BooksViewModel(this._repository);

  final BooksRepository _repository;

  BooksLoadState _state = BooksLoadState.initial;
  List<Book> _books = const [];
  String? _errorMessage;
  String _query = '';

  BooksLoadState get state => _state;
  List<Book> get books => List.unmodifiable(_books);
  String? get errorMessage => _errorMessage;
  String get query => _query;

  List<Book> get visibleBooks {
    final normalizedQuery = _query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return books;
    return _books
        .where((book) {
          return book.title.toLowerCase().contains(normalizedQuery) ||
              (book.subtitle?.toLowerCase().contains(normalizedQuery) ??
                  false) ||
              (book.isbn13?.contains(normalizedQuery) ?? false);
        })
        .toList(growable: false);
  }

  Future<void> loadBooks() async {
    _state = BooksLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _books = await _repository.getBooks();
      _state = BooksLoadState.data;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = BooksLoadState.error;
    }
    notifyListeners();
  }

  void setQuery(String query) {
    if (_query == query) return;
    _query = query;
    notifyListeners();
  }
}
