import '../../domain/entities/book_copy.dart';

class BookCopyModel {
  const BookCopyModel({
    required this.id,
    required this.bookId,
    required this.barcode,
    required this.status,
    required this.condition,
    required this.createdAt,
    required this.updatedAt,
    this.shelfLocation,
    this.notes,
  });

  final int id;
  final int bookId;
  final String barcode;
  final CopyStatus status;
  final CopyCondition condition;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? shelfLocation;
  final String? notes;

  factory BookCopyModel.fromJson(Map<String, dynamic> json) => BookCopyModel(
    id: json['id'] as int,
    bookId: json['book_id'] as int,
    barcode: json['barcode'] as String,
    status: _parseStatus(json['status'] as String),
    condition: _parseCondition(json['condition'] as String),
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
    shelfLocation: json['shelf_location'] as String?,
    notes: json['notes'] as String?,
  );

  BookCopy toEntity() => BookCopy(
    id: id,
    bookId: bookId,
    barcode: barcode,
    status: status,
    condition: condition,
    shelfLocation: shelfLocation,
    notes: notes,
  );

  static CopyStatus _parseStatus(String value) => switch (value) {
    'available' => CopyStatus.available,
    'on_loan' => CopyStatus.onLoan,
    'on_hold' => CopyStatus.onHold,
    'maintenance' => CopyStatus.maintenance,
    'lost' => CopyStatus.lost,
    'withdrawn' => CopyStatus.withdrawn,
    _ => throw FormatException('Unknown Atrium copy status: $value'),
  };

  static CopyCondition _parseCondition(String value) => switch (value) {
    'new' => CopyCondition.newCondition,
    'good' => CopyCondition.good,
    'fair' => CopyCondition.fair,
    'poor' => CopyCondition.poor,
    _ => throw FormatException('Unknown Atrium copy condition: $value'),
  };
}
