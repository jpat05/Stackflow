import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/atrium_api_exception.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/settings.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/settings_input_model.dart';
import '../models/settings_model.dart';

class AtriumProfileRepository implements ProfileRepository {
  const AtriumProfileRepository(this._dio);

  final Dio _dio;

  @override
  Future<User> getProfile(User authenticatedUser) =>
      guardAtriumRequest(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          ApiEndpoints.me,
        );
        final user = UserModel.fromJson(response.data!).toEntity();
        return User.fromAppUser(user);
      });

  @override
  Future<Settings> getSettings() => guardAtriumRequest(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.settings,
    );
    return SettingsModel.fromJson(response.data!).toEntity();
  });

  @override
  Future<Settings> updateSettings(Settings settings) =>
      guardAtriumRequest(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          ApiEndpoints.settings,
          data: SettingsInputModel.fromEntity(settings).toJson(),
        );
        return SettingsModel.fromJson(response.data!).toEntity();
      });
}
