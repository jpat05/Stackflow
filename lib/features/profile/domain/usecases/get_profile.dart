import '../entities/user.dart';
import '../repositories/profile_repository.dart';

class GetProfile {
  const GetProfile(this._repository);

  final ProfileRepository _repository;

  Future<User> call(User authenticatedUser) =>
      _repository.getProfile(authenticatedUser);
}
