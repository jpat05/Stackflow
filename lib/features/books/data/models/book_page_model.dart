import 'book_model.dart';

class BookPageModel {
  const BookPageModel({
    required this.items,
    required this.limit,
    required this.offset,
  });

  final List<BookModel> items;
  final int limit;
  final int offset;

  factory BookPageModel.fromJson(Map<String, dynamic> json) => BookPageModel(
    items: (json['items'] as List<dynamic>)
        .map((item) => BookModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
    limit: json['limit'] as int,
    offset: json['offset'] as int,
  );
}
