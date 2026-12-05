import 'app_exception.dart';

/// Traduce cualquier fallo en un mensaje seguro y legible para el usuario.
abstract final class ErrorHandler {
  static String messageFor(Object error) {
    if (error is AppException) return error.message;
    return 'Algo salió mal. Inténtalo de nuevo.';
  }
}
