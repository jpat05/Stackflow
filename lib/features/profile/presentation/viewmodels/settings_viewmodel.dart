import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/settings.dart';
import '../../domain/repositories/profile_repository.dart';

enum SettingsLoadState { initial, loading, data, saving, error }

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repository);

  final ProfileRepository _repository;

  SettingsLoadState _state = SettingsLoadState.initial;
  Settings? _settings;
  String? _errorMessage;

  SettingsLoadState get state => _state;
  Settings? get settings => _settings;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _state = SettingsLoadState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _settings = await _repository.getSettings();
      _state = SettingsLoadState.data;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = SettingsLoadState.error;
    }
    notifyListeners();
  }

  Future<bool> save(Settings settings, AppUser? user) async {
    if (user?.role.isAdmin != true) {
      _errorMessage = 'Solo los administradores pueden actualizar los ajustes de la biblioteca.';
      notifyListeners();
      return false;
    }
    _state = SettingsLoadState.saving;
    _errorMessage = null;
    notifyListeners();
    try {
      _settings = await _repository.updateSettings(settings);
      _state = SettingsLoadState.data;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = SettingsLoadState.data;
      notifyListeners();
      return false;
    }
  }
}
