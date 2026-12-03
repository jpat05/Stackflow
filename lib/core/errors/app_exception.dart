/// Base application exception carrying a user-presentable message.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Authentication and session related failures.
class AuthException extends AppException {
  const AuthException(super.message);
}
