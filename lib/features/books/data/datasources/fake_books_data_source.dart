import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/book_copy.dart';

class FakeBooksDataSource {
  FakeBooksDataSource();

  static const _delay = Duration(milliseconds: 350);

  static const List<Book> _books = [
    Book(
      id: 1,
      title: 'La mano izquierda de la oscuridad',
      subtitle: 'Un hito de la ficción especulativa',
      isbn13: '9780441478125',
      publisherId: 1,
      publishedYear: 1969,
      languageCode: 'es',
      pageCount: 304,
      description:
          'En el helado planeta Gethen, un enviado recorre un mundo cuya '
          'gente no tiene un género fijo ni un camino fácil hacia la '
          'confianza.',
    ),
    Book(
      id: 2,
      title: 'Una trenza de hierba sagrada',
      subtitle:
          'Sabiduría indígena, conocimiento científico y las enseñanzas '
          'de las plantas',
      isbn13: '9781571313560',
      publisherId: 2,
      publishedYear: 2013,
      languageCode: 'es',
      pageCount: 408,
      description:
          'Una botánica, miembro de la Nación Potawatomi, explora la '
          'relación recíproca entre las personas y el mundo vivo.',
    ),
    Book(
      id: 3,
      title: 'Los desposeídos',
      subtitle: 'Una utopía ambigua',
      isbn13: '9780061054884',
      publisherId: 1,
      publishedYear: 1974,
      languageCode: 'es',
      pageCount: 387,
      description:
          'Un físico deja su hogar anarquista para viajar a un planeta '
          'vecino y poner a prueba la posibilidad de la libertad en dos '
          'sociedades muy distintas.',
    ),
    Book(
      id: 4,
      title: 'Una guía para perderse',
      isbn13: '9780679738060',
      publisherId: 3,
      publishedYear: 2005,
      languageCode: 'es',
      pageCount: 224,
      description:
          'Una colección de ensayos sobre la incertidumbre, la atención y '
          'el arte de encontrar el camino a partir de haberse perdido.',
    ),
    Book(
      id: 5,
      title: 'El arte de la quietud',
      subtitle: 'Aventuras en ir a ninguna parte',
      isbn13: '9781476784724',
      publisherId: 4,
      publishedYear: 2014,
      languageCode: 'es',
      pageCount: 128,
      description:
          'Una breve meditación sobre las recompensas inesperadas de ir más '
          'despacio y dejar espacio para la quietud.',
    ),
  ];

  final List<BookCopy> _copies = [
    BookCopy(
      id: 101,
      bookId: 1,
      barcode: 'SF-000101',
      status: CopyStatus.available,
      condition: CopyCondition.good,
      shelfLocation: 'FIC · G 45',
    ),
    BookCopy(
      id: 102,
      bookId: 1,
      barcode: 'SF-000102',
      status: CopyStatus.onLoan,
      condition: CopyCondition.fair,
      shelfLocation: 'FIC · G 45',
    ),
    BookCopy(
      id: 201,
      bookId: 2,
      barcode: 'SF-000201',
      status: CopyStatus.available,
      condition: CopyCondition.newCondition,
      shelfLocation: 'NAT · K 12',
    ),
    BookCopy(
      id: 202,
      bookId: 2,
      barcode: 'SF-000202',
      status: CopyStatus.available,
      condition: CopyCondition.good,
      shelfLocation: 'NAT · K 12',
    ),
    BookCopy(
      id: 301,
      bookId: 3,
      barcode: 'SF-000301',
      status: CopyStatus.onLoan,
      condition: CopyCondition.good,
      shelfLocation: 'FIC · G 46',
    ),
    BookCopy(
      id: 401,
      bookId: 4,
      barcode: 'SF-000401',
      status: CopyStatus.maintenance,
      condition: CopyCondition.poor,
      shelfLocation: 'ENS · L 08',
    ),
    BookCopy(
      id: 501,
      bookId: 5,
      barcode: 'SF-000501',
      status: CopyStatus.available,
      condition: CopyCondition.good,
      shelfLocation: 'ENS · L 09',
    ),
  ];

  Future<List<Book>> getBooks() async {
    await Future<void>.delayed(_delay);
    return List.unmodifiable(_books);
  }

  Future<Book> getBookDetails(int bookId) async {
    await Future<void>.delayed(_delay);
    for (final book in _books) {
      if (book.id == bookId) return book;
    }
    throw const AppException('No se encontró este libro.');
  }

  Future<List<BookCopy>> getBookCopies(int bookId) async {
    await Future<void>.delayed(_delay);
    if (!_books.any((book) => book.id == bookId)) {
      throw const AppException('No se encontró este libro.');
    }
    return List.unmodifiable(_copies.where((copy) => copy.bookId == bookId));
  }

  Future<BookCopy> getCopy(int copyId) async {
    await Future<void>.delayed(_delay);
    for (final copy in _copies) {
      if (copy.id == copyId) return copy;
    }
    throw const AppException('No se encontró este ejemplar.');
  }

  Future<BookCopy> updateCopyStatus(int copyId, CopyStatus status) async {
    await Future<void>.delayed(_delay);
    final index = _copies.indexWhere((copy) => copy.id == copyId);
    if (index < 0) throw const AppException('No se encontró este ejemplar.');
    final current = _copies[index];
    final updated = BookCopy(
      id: current.id,
      bookId: current.bookId,
      barcode: current.barcode,
      status: status,
      condition: current.condition,
      shelfLocation: current.shelfLocation,
      notes: current.notes,
    );
    _copies[index] = updated;
    return updated;
  }

  Future<BookCopy> reserveCopy(int copyId) async {
    final index = _copies.indexWhere((copy) => copy.id == copyId);
    if (index < 0) throw const AppException('No se encontró este ejemplar.');
    if (_copies[index].status != CopyStatus.available) {
      throw const AppException('Este ejemplar ya no está disponible.');
    }

    final current = _copies[index];
    final reserved = BookCopy(
      id: current.id,
      bookId: current.bookId,
      barcode: current.barcode,
      status: CopyStatus.onLoan,
      condition: current.condition,
      shelfLocation: current.shelfLocation,
      notes: current.notes,
    );
    _copies[index] = reserved;
    return reserved;
  }
}
