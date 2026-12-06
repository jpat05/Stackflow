import '../../domain/entities/book.dart';

class BookInputModel {
  const BookInputModel({
    required this.title,
    this.isbn13,
    this.subtitle,
    this.publisherId,
    this.publishedYear,
    this.languageCode,
    this.pageCount,
    this.description,
    this.coverUrl,
  });

  final String title;
  final String? isbn13;
  final String? subtitle;
  final int? publisherId;
  final int? publishedYear;
  final String? languageCode;
  final int? pageCount;
  final String? description;
  final String? coverUrl;

  factory BookInputModel.fromEntity(Book book) => BookInputModel(
    title: book.title,
    isbn13: book.isbn13,
    subtitle: book.subtitle,
    publisherId: book.publisherId,
    publishedYear: book.publishedYear,
    languageCode: book.languageCode,
    pageCount: book.pageCount,
    description: book.description,
    coverUrl: book.coverUrl,
  );

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'title': title,
      'isbn13': isbn13,
      'subtitle': subtitle,
      'publisher_id': publisherId,
      'published_year': publishedYear,
      'language_code': languageCode,
      'page_count': pageCount,
      'description': description,
      'cover_url': coverUrl,
    };
    json.removeWhere((_, value) => value == null);
    return json;
  }
}
