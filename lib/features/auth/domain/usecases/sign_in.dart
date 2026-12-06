import '../entities/session.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<Session> call({required String email, required String password}) =>
      _repository.signIn(email: email, password: password);
}
