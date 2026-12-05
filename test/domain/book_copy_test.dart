import 'package:flutter_test/flutter_test.dart';
import 'package:stackflow/features/books/domain/entities/book_copy.dart';

void main() {
  group('CopyStatus', () {
    test('muestra las etiquetas en español', () {
      expect(CopyStatus.available.label, 'Disponible');
      expect(CopyStatus.onLoan.label, 'En préstamo');
      expect(CopyStatus.onHold.label, 'En espera');
      expect(CopyStatus.maintenance.label, 'En mantenimiento');
      expect(CopyStatus.lost.label, 'Perdido');
      expect(CopyStatus.withdrawn.label, 'Retirado');
    });
  });

  group('CopyCondition', () {
    test('muestra las etiquetas en español', () {
      expect(CopyCondition.newCondition.label, 'Nuevo');
      expect(CopyCondition.good.label, 'Bueno');
      expect(CopyCondition.fair.label, 'Aceptable');
      expect(CopyCondition.poor.label, 'Deteriorado');
    });
  });
}
