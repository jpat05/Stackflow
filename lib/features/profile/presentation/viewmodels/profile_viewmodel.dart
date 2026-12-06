import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_profile.dart';

enum ProfileLoadState { initial, loading, data, error }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._getProfile);

  final GetProfile _getProfile;

  ProfileLoadState _state = ProfileLoadState.initial;
  User? _user;
  String? _errorMessage;
  int? _requestedUserId;

  ProfileLoadState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;

  Future<void> load(AppUser? authenticatedUser) async {
    if (authenticatedUser == null) {
      _user = null;
      _state = ProfileLoadState.initial;
      _errorMessage = null;
      _requestedUserId = null;
      notifyListeners();
      return;
    }
    if (_requestedUserId == authenticatedUser.id &&
        (_state == ProfileLoadState.loading ||
            _state == ProfileLoadState.data)) {
      return;
    }

    _requestedUserId = authenticatedUser.id;
    _state = ProfileLoadState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _getProfile(User.fromAppUser(authenticatedUser));
      _state = ProfileLoadState.data;
    } catch (error) {
      _errorMessage = ErrorHandler.messageFor(error);
      _state = ProfileLoadState.error;
    }
    notifyListeners();
  }
}
