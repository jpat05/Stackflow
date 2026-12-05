import 'package:flutter/foundation.dart';

import 'app_user.dart';

/// Sesión con token de portador devuelta por Atrium.
@immutable
class Session {
  const Session({
    required this.token,
    required this.expiresAt,
    required this.user,
  });

  final String token;
  final DateTime expiresAt;
  final AppUser user;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
