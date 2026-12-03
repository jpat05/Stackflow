import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_handler.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';

/// Presentation state for authentication and the active session.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  Session? _session;
  bool _isLoading = false;
  bool _isRestoring = false;
  String? _errorMessage;

  Session? get session => _session;
  AppUser? get user => _session?.user;
  bool get isAuthenticated => _session != null;
  bool get isLoading => _isLoading;
  bool get isRestoring => _isRestoring;
  String? get errorMessage => _errorMessage;

  /// Attempts to recover a previously stored session.
  Future<void> restoreSession() async {
    if (_isRestoring) return;

    _isRestoring = true;
    notifyListeners();

    try {
      final restored = await _repository.restoreSession();
      // A sign-in may have completed while the session was being restored.
      _session ??= restored;
    } catch (error) {
      if (_session == null) {
        _errorMessage = ErrorHandler.messageFor(error);
      }
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    return _runAuth(
      () => _repository.signIn(email: email, password: password),
      fallbackMessage: 'Something went wrong while signing in. Try again.',
    );
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _runAuth(
      () => _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      ),
      fallbackMessage: 'Something went wrong while creating your account.',
    );
  }

  Future<void> signOut() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signOut();
    } catch (error) {
      if (error is! AppException) {
        _errorMessage = ErrorHandler.messageFor(error);
      }
    } finally {
      _session = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _runAuth(
    Future<Session> Function() action, {
    required String fallbackMessage,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await action();
      return true;
    } on AppException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = fallbackMessage;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
