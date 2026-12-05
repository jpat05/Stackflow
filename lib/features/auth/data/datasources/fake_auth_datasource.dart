import '../../domain/entities/app_user.dart';
import '../../domain/entities/session.dart';
import '../../../../core/errors/app_exception.dart';

/// Sustituto en memoria de los endpoints de autenticación de Atrium.
///
/// Mantiene la interfaz totalmente interactiva mientras se conecta la fuente
/// de datos real con Dio. Basta con reemplazar esta clase por una fuente de
/// datos remota; la capa de presentación no necesita cambios.
class FakeAuthDataSource {
  const FakeAuthDataSource();

  static const _networkDelay = Duration(milliseconds: 650);

  Future<Session> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_networkDelay);

    // Ruta de fallo deliberada para demostrar el estado de error.
    if (email.toLowerCase().endsWith('@error.dev') ||
        password == 'wrongpassword') {
      throw const AuthException(
        'No pudimos verificar esas credenciales. Inténtalo de nuevo.',
      );
    }

    final role = _roleFor(email);
    return Session(
      token: 'fake-session-token',
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
      user: AppUser(
        id: 1,
        email: email.toLowerCase(),
        fullName: _displayName(email),
        role: role,
        status: UserStatus.active,
      ),
    );
  }

  Future<Session> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_networkDelay);

    if (password.length < 12) {
      throw const AuthException(
        'La contraseña debe tener al menos 12 caracteres.',
      );
    }

    return Session(
      token: 'fake-session-token',
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
      user: AppUser(
        id: 1,
        email: email.toLowerCase(),
        fullName: fullName.trim(),
        role: UserRole.member,
        status: UserStatus.active,
      ),
    );
  }

  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  Future<Session?> restore() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    // No hay sesión persistida hasta conectar flutter_secure_storage.
    return null;
  }

  UserRole _roleFor(String email) {
    final local = email.toLowerCase().split('@').first;
    if (local.startsWith('admin')) return UserRole.admin;
    if (local.startsWith('librarian')) return UserRole.librarian;
    return UserRole.member;
  }

  String _displayName(String email) {
    final local = email.split('@').first;
    final words = local
        .replaceAll(RegExp(r'[._\-]+'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);

    if (words.isEmpty) return 'Lector de Stackflow';

    return words
        .map(
          (word) => word.length == 1
              ? word.toUpperCase()
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
