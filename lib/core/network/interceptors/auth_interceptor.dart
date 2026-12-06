import 'package:dio/dio.dart';

import '../../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage);

  final SecureStorageService _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final credentials = await _storage.readSessionCredentials();
    if (credentials != null) {
      options.headers['Authorization'] = 'Bearer ${credentials.token}';
    }
    handler.next(options);
  }
}
