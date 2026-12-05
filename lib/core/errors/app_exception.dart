/// Excepción base de la aplicación con un mensaje apto para mostrar al usuario.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fallos relacionados con la autenticación y la sesión.
class AuthException extends AppException {
  const AuthException(super.message);
}
