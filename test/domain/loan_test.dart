import 'package:flutter_test/flutter_test.dart';
import 'package:stackflow/features/loans/domain/entities/loan.dart';

void main() {
  group('LoanStatus', () {
    test('muestra las etiquetas en español', () {
      expect(LoanStatus.active.label, 'Activo');
      expect(LoanStatus.returned.label, 'Devuelto');
    });
  });

  group('Loan.isOverdue', () {
    Loan buildLoan({required LoanStatus status, required DateTime dueAt}) {
      final now = DateTime.now();
      return Loan(
        id: 1,
        copyId: 1,
        userId: 1,
        status: status,
        borrowedAt: now.subtract(const Duration(days: 10)),
        dueAt: dueAt,
        renewalsCount: 0,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)),
      );
    }

    test('un préstamo activo con fecha pasada está vencido', () {
      final loan = buildLoan(
        status: LoanStatus.active,
        dueAt: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(loan.isOverdue, isTrue);
    });

    test('un préstamo activo con fecha futura no está vencido', () {
      final loan = buildLoan(
        status: LoanStatus.active,
        dueAt: DateTime.now().add(const Duration(days: 3)),
      );

      expect(loan.isOverdue, isFalse);
    });

    test('un préstamo devuelto no cuenta como vencido', () {
      final loan = buildLoan(
        status: LoanStatus.returned,
        dueAt: DateTime.now().subtract(const Duration(days: 5)),
      );

      expect(loan.isOverdue, isFalse);
    });
  });
}
