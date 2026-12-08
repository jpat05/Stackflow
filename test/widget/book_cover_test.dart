import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stackflow/features/books/domain/entities/book.dart';
import 'package:stackflow/features/books/presentation/widgets/book_cover.dart';

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Center(child: SizedBox(width: 200, height: 280, child: child)),
    ),
  );
}

void main() {
  testWidgets('BookCover uses the remote image when coverUrl is present', (
    tester,
  ) async {
    const book = Book(
      id: 1,
      title: 'Cien años de soledad',
      coverUrl: 'https://example.invalid/cover.jpg',
    );

    await tester.pumpWidget(_host(const BookCover(book: book)));

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<NetworkImage>());
    expect((image.image as NetworkImage).url, book.coverUrl);

    // The widget test HTTP client rejects the request; the generated cover is
    // the required fallback.
    await tester.pumpAndSettle();
    expect(find.text('STACKFLOW  ·  EDICIONES'), findsOneWidget);
  });

  testWidgets('BookCover falls back when coverUrl is missing', (tester) async {
    const book = Book(id: 2, title: 'Rayuela');

    await tester.pumpWidget(_host(const BookCover(book: book)));

    expect(find.byType(Image), findsNothing);
    expect(find.text('STACKFLOW  ·  EDICIONES'), findsOneWidget);
    expect(find.text('Rayuela'), findsOneWidget);
  });
}
