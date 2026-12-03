import '../entities/session.dart';

/// Contract for authentication. The implementation will be swapped to use
/// Atrium's `POST /auth/login`, `POST /auth/logout` and `GET /me` operations.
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
