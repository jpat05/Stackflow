import '../../domain/entities/app_user.dart';
import '../../domain/entities/session.dart';
import '../../../../core/errors/app_exception.dart';

/// In-memory stand-in for Atrium's authentication endpoints.
///
/// This keeps the UI fully interactive while the real Dio data source is
/// wired. Replace this class with a remote data source; the presentation
/// layer does not need to change.
class FakeAuthDataSource {
  const FakeAuthDataSource();

  static const _networkDelay = Duration(milliseconds: 650);

  Future<Session> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_networkDelay);

    // Deliberate failure path for demonstrating the error state.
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
    // No persisted session until flutter_secure_storage is wired.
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

    if (words.isEmpty) return 'Stackflow Reader';

    return words
        .map(
          (word) => word.length == 1
              ? word.toUpperCase()
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
