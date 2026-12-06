import '../entities/book.dart';
import '../repositories/books_repository.dart';

class GetBookDetails {
  const GetBookDetails(this._repository);

  final BooksRepository _repository;

  Future<Book> call(int bookId) => _repository.getBookDetails(bookId);
}
