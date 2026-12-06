import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

class AtriumApiException extends AppException {
  const AtriumApiException(
    super.message, {
    this.statusCode,
    this.code,
  });

  final int? statusCode;
  final String? code;
}

Future<T> guardAtriumRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    final responseData = error.response?.data;
    final responseError = responseData is Map<String, dynamic>
        ? responseData['error']
        : null;
    final errorMap = responseError is Map<String, dynamic>
        ? responseError
        : null;
    final message = errorMap?['message'];
    final code = errorMap?['code'];

    throw AtriumApiException(
      message is String ? message : _fallbackMessage(error),
      statusCode: error.response?.statusCode,
      code: code is String ? code : null,
    );
  }
}

String _fallbackMessage(DioException error) {
  if (error.response?.statusCode == 401) {
    return 'Tu sesión ha expirado. Inicia sesión nuevamente.';
  }
  if (error.response?.statusCode == 403) {
    return 'No tienes permiso para realizar esta operación.';
  }
  if (error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout ||
      error.type == DioExceptionType.connectionError) {
    return 'No se pudo conectar con Atrium. Verifica tu conexión e inténtalo de nuevo.';
  }
  return 'Atrium no pudo completar la solicitud. Inténtalo de nuevo.';
}
