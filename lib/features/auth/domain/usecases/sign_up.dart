import '../entities/session.dart';
import '../repositories/auth_repository.dart';

class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  Future<Session> call({
    required String fullName,
    required String email,
    required String password,
  }) => _repository.signUp(
    fullName: fullName,
    email: email,
    password: password,
  );
}
