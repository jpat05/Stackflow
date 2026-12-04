import '../entities/settings.dart';
import '../entities/user.dart';

abstract interface class ProfileRepository {
  Future<User> getProfile(User authenticatedUser);

  Future<Settings> getSettings();

  Future<Settings> updateSettings(Settings settings);
}
