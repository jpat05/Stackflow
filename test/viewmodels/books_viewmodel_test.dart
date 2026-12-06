import 'package:flutter_test/flutter_test.dart';

import 'package:stackflow/core/errors/app_exception.dart';
import 'package:stackflow/features/books/data/datasources/fake_books_data_source.dart';
import 'package:stackflow/features/books/data/repositories/fake_books_repository.dart';
import 'package:stackflow/features/books/domain/entities/book.dart';
import 'package:stackflow/features/books/domain/entities/book_copy.dart';
import 'package:stackflow/features/books/domain/repositories/books_repository.dart';
import 'package:stackflow/features/books/domain/usecases/get_books.dart';
import 'package:stackflow/features/books/presentation/viewmodels/books_viewmodel.dart';

class _FailingBooksRepository implements BooksRepository {
  const _FailingBooksRepository();

  @override
  Future<List<Book>> getBooks() async {
    throw const AppException('No se pudieron cargar los libros.');
  }

  @override
  Future<Book> getBookDetails(int bookId) => throw UnimplementedError();

  @override
  Future<List<BookCopy>> getBookCopies(int bookId) =>
      throw UnimplementedError();

  @override
  Future<BookCopy> getCopy(int copyId) => throw UnimplementedError();
}

void main() {
  BooksViewModel buildViewModel() =>
      BooksViewModel(
        GetBooks(FakeBooksRepository(FakeBooksDataSource())),
      );

  group('BooksViewModel', () {
    test('carga los 5 libros del catálogo', () async {
      final viewModel = buildViewModel();

      await viewModel.loadBooks();

      expect(viewModel.state, BooksLoadState.data);
      expect(viewModel.books, hasLength(5));
    });

    test('busca por título sin distinguir mayúsculas', () async {
      final viewModel = buildViewModel();
      await viewModel.loadBooks();

      viewModel.setQuery('dispossessed');

      expect(viewModel.visibleBooks, hasLength(1));
      expect(viewModel.visibleBooks.first.title, 'The Dispossessed');
    });

    test('busca por subtítulo', () async {
      final viewModel = buildViewModel();
      await viewModel.loadBooks();

      viewModel.setQuery('ambiguous');

      expect(viewModel.visibleBooks, hasLength(1));
      expect(viewModel.visibleBooks.first.title, 'The Dispossessed');
    });

    test('busca por ISBN', () async {
      final viewModel = buildViewModel();
      await viewModel.loadBooks();

      viewModel.setQuery('9781571313560');

      expect(viewModel.visibleBooks, hasLength(1));
      expect(viewModel.visibleBooks.first.title, 'Braiding Sweetgrass');
    });

    test('devuelve una lista vacía si no hay coincidencias', () async {
      final viewModel = buildViewModel();
      await viewModel.loadBooks();

      viewModel.setQuery('no-existe-este-libro');

      expect(viewModel.visibleBooks, isEmpty);
    });

    test('guarda el mensaje de error si falla la carga', () async {
      final viewModel = BooksViewModel(GetBooks(const _FailingBooksRepository()));

      await viewModel.loadBooks();

      expect(viewModel.state, BooksLoadState.error);
      expect(viewModel.errorMessage, 'No se pudieron cargar los libros.');
    });
  });
}
