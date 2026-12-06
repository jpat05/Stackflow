import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/atrium_api_exception.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/book_copy.dart';
import '../../domain/repositories/books_repository.dart';
import '../models/book_copy_model.dart';
import '../models/book_copy_page_model.dart';
import '../models/book_model.dart';
import '../models/book_page_model.dart';

class AtriumBooksRepository implements BooksRepository {
  const AtriumBooksRepository(this._dio);

  final Dio _dio;

  static const _pageSize = 100;

  @override
  Future<List<Book>> getBooks() => guardAtriumRequest(() async {
    final books = <Book>[];
    var offset = 0;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.books,
        queryParameters: {'limit': _pageSize, 'offset': offset},
      );
      final page = BookPageModel.fromJson(response.data!);
      books.addAll(page.items.map((model) => model.toEntity()));
      if (page.items.length < _pageSize) return books;
      offset += page.items.length;
    }
  });

  @override
  Future<Book> getBookDetails(int bookId) => guardAtriumRequest(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.book(bookId),
    );
    return BookModel.fromJson(response.data!).toEntity();
  });

  @override
  Future<List<BookCopy>> getBookCopies(int bookId) =>
      guardAtriumRequest(() async {
        final copies = <BookCopy>[];
        var offset = 0;
        while (true) {
          final response = await _dio.get<Map<String, dynamic>>(
            ApiEndpoints.bookCopies(bookId),
            queryParameters: {'limit': _pageSize, 'offset': offset},
          );
          final page = BookCopyPageModel.fromJson(response.data!);
          copies.addAll(page.items.map((model) => model.toEntity()));
          if (page.items.length < _pageSize) return copies;
          offset += page.items.length;
        }
      });

  @override
  Future<BookCopy> getCopy(int copyId) => guardAtriumRequest(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.copy(copyId),
    );
    return BookCopyModel.fromJson(response.data!).toEntity();
  });
}
