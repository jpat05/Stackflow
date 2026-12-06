import '../entities/book.dart';
import '../repositories/books_repository.dart';

class GetBooks {
  const GetBooks(this._repository);

  final BooksRepository _repository;

  Future<List<Book>> call() => _repository.getBooks();
}
