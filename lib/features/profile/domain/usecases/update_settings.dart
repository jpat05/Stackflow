import '../entities/settings.dart';
import '../repositories/profile_repository.dart';

class UpdateSettings {
  const UpdateSettings(this._repository);

  final ProfileRepository _repository;

  Future<Settings> call(Settings settings) =>
      _repository.updateSettings(settings);
}
