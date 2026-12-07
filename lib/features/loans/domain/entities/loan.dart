import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/app_user.dart';

enum LoanStatus {
  active,
  returned;

  String get label => switch (this) {
    LoanStatus.active => 'Activo',
    LoanStatus.returned => 'Devuelto',
  };
}

@immutable
class Loan {
  const Loan({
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

  bool get isOverdue =>
      status == LoanStatus.active && dueAt.isBefore(DateTime.now());
}

@immutable
class LoanMember {
  const LoanMember({
    required this.id,
    required this.fullName,
    required this.status,
  });

  final int id;
  final String fullName;
  final UserStatus status;

  bool get isActive => status == UserStatus.active;
}
