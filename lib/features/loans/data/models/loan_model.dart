import '../../domain/entities/loan.dart';

class LoanModel {
  const LoanModel({
    required this.id,
    required this.copyId,
    required this.userId,
    required this.status,
    required this.borrowedAt,
    required this.dueAt,
    required this.renewalsCount,
    required this.createdAt,
    required this.updatedAt,
    this.returnedAt,
    this.issuedBy,
    this.receivedBy,
    this.notes,
  });

  final int id;
  final int copyId;
  final int userId;
  final LoanStatus status;
  final DateTime borrowedAt;
  final DateTime dueAt;
  final int renewalsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? returnedAt;
  final int? issuedBy;
  final int? receivedBy;
  final String? notes;

  factory LoanModel.fromJson(Map<String, dynamic> json) => LoanModel(
    id: json['id'] as int,
    copyId: json['copy_id'] as int,
    userId: json['user_id'] as int,
    status: switch (json['status'] as String) {
      'active' => LoanStatus.active,
      'returned' => LoanStatus.returned,
      final value => throw FormatException(
        'Unknown Atrium loan status: $value',
      ),
    },
    borrowedAt: DateTime.parse(json['borrowed_at'] as String),
    dueAt: DateTime.parse(json['due_at'] as String),
    renewalsCount: json['renewals_count'] as int,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
    returnedAt: json['returned_at'] == null
        ? null
        : DateTime.parse(json['returned_at'] as String),
    issuedBy: json['issued_by'] as int?,
    receivedBy: json['received_by'] as int?,
    notes: json['notes'] as String?,
  );

  Loan toEntity() => Loan(
    id: id,
    copyId: copyId,
    userId: userId,
    status: status,
    borrowedAt: borrowedAt,
    dueAt: dueAt,
    renewalsCount: renewalsCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
    returnedAt: returnedAt,
    issuedBy: issuedBy,
    receivedBy: receivedBy,
    notes: notes,
  );
}
