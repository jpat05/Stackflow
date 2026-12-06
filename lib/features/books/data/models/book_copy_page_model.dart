import 'book_copy_model.dart';

class BookCopyPageModel {
  const BookCopyPageModel({
    required this.items,
    required this.limit,
    required this.offset,
  });

  final List<BookCopyModel> items;
  final int limit;
  final int offset;

  factory BookCopyPageModel.fromJson(Map<String, dynamic> json) =>
      BookCopyPageModel(
        items: (json['items'] as List<dynamic>)
            .map((item) => BookCopyModel.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
        limit: json['limit'] as int,
        offset: json['offset'] as int,
      );
}
