import '../entities/book.dart';
import '../entities/book_copy.dart';

abstract interface class BooksRepository {
  Future<List<Book>> getBooks();

  Future<Book> getBookDetails(int bookId);

  Future<List<BookCopy>> getBookCopies(int bookId);

  Future<BookCopy> getCopy(int copyId);
}
