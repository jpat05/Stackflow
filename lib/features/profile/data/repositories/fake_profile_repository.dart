import '../../domain/entities/settings.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/fake_profile_data_source.dart';

class FakeProfileRepository implements ProfileRepository {
  const FakeProfileRepository(this._dataSource);

  final FakeProfileDataSource _dataSource;

  @override
  Future<User> getProfile(User authenticatedUser) =>
      _dataSource.getProfile(authenticatedUser);

  @override
  Future<Settings> getSettings() => _dataSource.getSettings();

  @override
  Future<Settings> updateSettings(Settings settings) =>
      _dataSource.updateSettings(settings);
}
