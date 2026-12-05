import 'package:flutter/foundation.dart';

/// Roles exposed by Atrium.
enum UserRole {
  member,
  librarian,
  admin;

  String get label => switch (this) {
    UserRole.member => 'Miembro',
    UserRole.librarian => 'Bibliotecario',
    UserRole.admin => 'Administrador',
  };

  bool get isLibrarianOrAdmin =>
      this == UserRole.librarian || this == UserRole.admin;

  bool get isAdmin => this == UserRole.admin;
}

/// Account states exposed by Atrium.
enum UserStatus {
  active,
  suspended,
  inactive;

  String get label => switch (this) {
    UserStatus.active => 'Activo',
    UserStatus.suspended => 'Suspendido',
    UserStatus.inactive => 'Inactivo',
  };
}

/// The authenticated user as presented by the session.
@immutable
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.status,
  });

  final int id;
  final String email;
  final String fullName;
  final UserRole role;
  final UserStatus status;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Lector';
    return parts.first;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'S';
    if (parts.length == 1) {
      final name = parts.first;
      return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    }

    final first = parts.first.substring(0, 1);
    final last = parts.last.substring(0, 1);
    return (first + last).toUpperCase();
  }
}
