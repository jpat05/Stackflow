import '../entities/book_copy.dart';
import '../repositories/books_repository.dart';

class GetCopy {
  const GetCopy(this._repository);

  final BooksRepository _repository;

  Future<BookCopy> call(int copyId) => _repository.getCopy(copyId);
}
