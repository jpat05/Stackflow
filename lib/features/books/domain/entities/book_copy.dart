import 'package:flutter/foundation.dart';

enum CopyStatus {
  available,
  onLoan,
  onHold,
  maintenance,
  lost,
  withdrawn;

  String get label => switch (this) {
    CopyStatus.available => 'Available',
    CopyStatus.onLoan => 'On loan',
    CopyStatus.onHold => 'On hold',
    CopyStatus.maintenance => 'Maintenance',
    CopyStatus.lost => 'Lost',
    CopyStatus.withdrawn => 'Withdrawn',
  };
}

enum CopyCondition {
  newCondition,
  good,
  fair,
  poor;

  String get label => switch (this) {
    CopyCondition.newCondition => 'New',
    CopyCondition.good => 'Good',
    CopyCondition.fair => 'Fair',
    CopyCondition.poor => 'Poor',
  };
}

@immutable
class BookCopy {
  const BookCopy({
    required this.id,
    required this.bookId,
    required this.barcode,
    required this.status,
    required this.condition,
    this.shelfLocation,
    this.notes,
  });

  final int id;
  final int bookId;
  final String barcode;
  final CopyStatus status;
  final CopyCondition condition;
  final String? shelfLocation;
  final String? notes;
}
