import '../entities/settings.dart';
import '../repositories/profile_repository.dart';

class GetSettings {
  const GetSettings(this._repository);

  final ProfileRepository _repository;

  Future<Settings> call() => _repository.getSettings();
}
