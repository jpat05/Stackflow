import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/fake_auth_datasource.dart';

/// In-memory implementation of [AuthRepository] backed by [FakeAuthDataSource].
///
/// Replace with a Dio-backed implementation when wiring Atrium.
class FakeAuthRepository implements AuthRepository {
  const FakeAuthRepository(this._dataSource);

  final FakeAuthDataSource _dataSource;

  @override
  Future<Session> signIn({required String email, required String password}) {
    return _dataSource.login(email: email, password: password);
  }

  @override
  Future<Session> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _dataSource.register(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() => _dataSource.logout();

  @override
  Future<Session?> restoreSession() => _dataSource.restore();
}
