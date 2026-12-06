import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/atrium_api_exception.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/login_request_model.dart';
import '../models/register_request_model.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';

class AtriumAuthRepository implements AuthRepository {
  const AtriumAuthRepository(this._dio, this._storage);

  final Dio _dio;
  final SecureStorageService _storage;

  @override
  Future<Session> signIn({required String email, required String password}) {
    return guardAtriumRequest(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: LoginRequestModel(email: email, password: password).toJson(),
      );
      final session = SessionModel.fromJson(response.data!).toEntity();
      await _storage.saveSessionCredentials(
        token: session.token,
        expiresAt: session.expiresAt,
      );
      return session;
    });
  }

  @override
  Future<Session> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return guardAtriumRequest(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.register,
        data: RegisterRequestModel(
          email: email,
          fullName: fullName,
          password: password,
        ).toJson(),
      );
      UserModel.fromJson(response.data!);
      return signIn(email: email, password: password);
    });
  }

  @override
  Future<void> signOut() {
    return guardAtriumRequest(() async {
      try {
        await _dio.post<void>(ApiEndpoints.logout);
      } finally {
        await _storage.clearSession();
      }
    });
  }

  @override
  Future<Session?> restoreSession() async {
    final credentials = await _storage.readSessionCredentials();
    if (credentials == null) return null;

    try {
      final user = await guardAtriumRequest(() async {
        final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
        return UserModel.fromJson(response.data!).toEntity();
      });
      return Session(
        token: credentials.token,
        expiresAt: credentials.expiresAt,
        user: user,
      );
    } on AtriumApiException catch (error) {
      if (error.statusCode == 401) {
        await _storage.clearSession();
        return null;
      }
      rethrow;
    }
  }
}
