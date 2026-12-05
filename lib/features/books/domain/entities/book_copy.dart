import 'package:flutter/foundation.dart';

enum CopyStatus {
  available,
  onLoan,
  onHold,
  maintenance,
  lost,
  withdrawn;

  String get label => switch (this) {
    CopyStatus.available => 'Disponible',
    CopyStatus.onLoan => 'En préstamo',
    CopyStatus.onHold => 'En espera',
    CopyStatus.maintenance => 'En mantenimiento',
    CopyStatus.lost => 'Perdido',
    CopyStatus.withdrawn => 'Retirado',
  };
}

enum CopyCondition {
  newCondition,
  good,
  fair,
  poor;

  String get label => switch (this) {
    CopyCondition.newCondition => 'Nuevo',
    CopyCondition.good => 'Bueno',
    CopyCondition.fair => 'Aceptable',
    CopyCondition.poor => 'Deteriorado',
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
