import '../entities/book_copy.dart';
import '../repositories/books_repository.dart';

class GetBookCopies {
  const GetBookCopies(this._repository);

  final BooksRepository _repository;

  Future<List<BookCopy>> call(int bookId) =>
      _repository.getBookCopies(bookId);
}
