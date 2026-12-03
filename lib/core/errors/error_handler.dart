import 'app_exception.dart';

/// Translates arbitrary failures into safe, user-facing messages.
abstract final class ErrorHandler {
  static String messageFor(Object error) {
    if (error is AppException) return error.message;
    return 'Something went wrong. Please try again.';
  }
}
