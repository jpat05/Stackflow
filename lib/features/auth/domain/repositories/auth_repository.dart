import '../entities/session.dart';

/// Contrato de autenticación. La implementación se sustituirá por las
/// operaciones `POST /auth/login`, `POST /auth/logout` y `GET /me` de Atrium.
abstract interface class AuthRepository {
  Future<Session> signIn({required String email, required String password});

  Future<Session> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<Session?> restoreSession();
}
