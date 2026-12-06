import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';
import 'interceptors/auth_interceptor.dart';

class ApiClient {
  ApiClient({required SecureStorageService storage, String? baseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl:
              baseUrl ??
              const String.fromEnvironment(
                'ATRIUM_BASE_URL',
                defaultValue: 'http://localhost:8080',
              ),
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
      ) {
    dio.interceptors.add(AuthInterceptor(storage));
  }

  final Dio dio;
}
