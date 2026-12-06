import '../../domain/entities/book_copy.dart';

class BookCopyInputModel {
  const BookCopyInputModel({
    required this.barcode,
    required this.condition,
    this.shelfLocation,
    this.notes,
  });

  final String barcode;
  final CopyCondition condition;
  final String? shelfLocation;
  final String? notes;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'barcode': barcode,
      'condition': switch (condition) {
        CopyCondition.newCondition => 'new',
        CopyCondition.good => 'good',
        CopyCondition.fair => 'fair',
        CopyCondition.poor => 'poor',
      },
      'shelf_location': shelfLocation,
      'notes': notes,
    };
    json.removeWhere((_, value) => value == null);
    return json;
  }
}
