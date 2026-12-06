import 'package:flutter_test/flutter_test.dart';
import 'package:stackflow/features/auth/domain/entities/app_user.dart';

void main() {
  group('UserRole', () {
    test('muestra las etiquetas en español', () {
      expect(UserRole.member.label, 'Miembro');
      expect(UserRole.librarian.label, 'Bibliotecario');
      expect(UserRole.admin.label, 'Administrador');
    });

    test('isLibrarianOrAdmin es true solo para bibliotecario y admin', () {
      expect(UserRole.member.isLibrarianOrAdmin, isFalse);
      expect(UserRole.librarian.isLibrarianOrAdmin, isTrue);
      expect(UserRole.admin.isLibrarianOrAdmin, isTrue);
    });

    test('isAdmin es true solo para admin', () {
      expect(UserRole.member.isAdmin, isFalse);
      expect(UserRole.librarian.isAdmin, isFalse);
      expect(UserRole.admin.isAdmin, isTrue);
    });
  });

  group('UserStatus', () {
    test('muestra las etiquetas en español', () {
      expect(UserStatus.active.label, 'Activo');
      expect(UserStatus.suspended.label, 'Suspendido');
      expect(UserStatus.inactive.label, 'Inactivo');
    });
  });

  group('AppUser', () {
    AppUser buildUser(String fullName) => AppUser(
      id: 1,
      email: 'demo@stackflow.com',
      fullName: fullName,
      role: UserRole.member,
      status: UserStatus.active,
    );

    test('firstName toma la primera palabra', () {
      expect(buildUser('Ana María López').firstName, 'Ana');
    });

    test('firstName usa "Lector" si el nombre está vacío', () {
      expect(buildUser('   ').firstName, 'Lector');
    });

    test('initials usa la primera y la última palabra', () {
      expect(buildUser('Ana López').initials, 'AL');
    });

    test('initials con una sola palabra usa sus dos primeras letras', () {
      expect(buildUser('Ana').initials, 'AN');
    });

    test('initials usa "S" si el nombre está vacío', () {
      expect(buildUser('   ').initials, 'S');
    });
  });
}
