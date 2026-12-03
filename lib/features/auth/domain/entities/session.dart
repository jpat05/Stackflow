import 'package:flutter/foundation.dart';

import 'app_user.dart';

/// A bearer session returned by Atrium.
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
