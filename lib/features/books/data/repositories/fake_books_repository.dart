import '../../domain/entities/book.dart';
import '../../domain/entities/book_copy.dart';
import '../../domain/repositories/books_repository.dart';
import '../datasources/fake_books_data_source.dart';

class FakeBooksRepository implements BooksRepository {
  const FakeBooksRepository(this._dataSource);

  final FakeBooksDataSource _dataSource;

  @override
  Future<List<Book>> getBooks() => _dataSource.getBooks();

  @override
  Future<Book> getBookDetails(int bookId) => _dataSource.getBookDetails(bookId);

  @override
  Future<List<BookCopy>> getBookCopies(int bookId) =>
      _dataSource.getBookCopies(bookId);

  @override
  Future<BookCopy> getCopy(int copyId) => _dataSource.getCopy(copyId);
}
