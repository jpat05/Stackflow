import 'package:flutter/foundation.dart';

@immutable
class Book {
  const Book({
    required this.id,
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

  final int id;
  final String title;
  final String? isbn13;
  final String? subtitle;
  final int? publisherId;
  final int? publishedYear;
  final String? languageCode;
  final int? pageCount;
  final String? description;
  final String? coverUrl;
}
