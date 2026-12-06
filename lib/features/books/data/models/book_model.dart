import '../../domain/entities/book.dart';

class BookModel {
  const BookModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.isbn13,
    this.subtitle,
    this.publisherId,
    this.publishedYear,
    this.languageCode,
    this.pageCount,
    this.description,
    this.coverUrl,
  });

  final int id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? isbn13;
  final String? subtitle;
  final int? publisherId;
  final int? publishedYear;
  final String? languageCode;
  final int? pageCount;
  final String? description;
  final String? coverUrl;

  factory BookModel.fromJson(Map<String, dynamic> json) => BookModel(
    id: json['id'] as int,
    title: json['title'] as String,
    isbn13: json['isbn13'] as String?,
    subtitle: json['subtitle'] as String?,
    publisherId: json['publisher_id'] as int?,
    publishedYear: json['published_year'] as int?,
    languageCode: json['language_code'] as String?,
    pageCount: json['page_count'] as int?,
    description: json['description'] as String?,
    coverUrl: json['cover_url'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Book toEntity() => Book(
    id: id,
    title: title,
    isbn13: isbn13,
    subtitle: subtitle,
    publisherId: publisherId,
    publishedYear: publishedYear,
    languageCode: languageCode,
    pageCount: pageCount,
    description: description,
    coverUrl: coverUrl,
  );
}
