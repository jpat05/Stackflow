import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StoredSessionCredentials {
  const StoredSessionCredentials({
    required this.token,
    required this.expiresAt,
  });

  final String token;
  final DateTime expiresAt;
}

class SecureStorageService {
  const SecureStorageService({
    this._storage = const FlutterSecureStorage(),
  });

  static const _sessionKey = 'atrium.session_credentials';

  final FlutterSecureStorage _storage;

  Future<void> saveSessionCredentials({
    required String token,
    required DateTime expiresAt,
  }) {
    return _storage.write(
      key: _sessionKey,
      value: jsonEncode({
        'token': token,
        'expires_at': expiresAt.toUtc().toIso8601String(),
      }),
    );
  }

  Future<StoredSessionCredentials?> readSessionCredentials() async {
    final storedValue = await _storage.read(key: _sessionKey);
    if (storedValue == null) return null;

    final decoded = jsonDecode(storedValue);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored session credentials are invalid.');
    }

    final token = decoded['token'];
    final expiresAtValue = decoded['expires_at'];
    if (token is! String || token.isEmpty || expiresAtValue is! String) {
      throw const FormatException('Stored session credentials are invalid.');
    }

    final expiresAt = DateTime.tryParse(expiresAtValue);
    if (expiresAt == null) {
      throw const FormatException('Stored session expiry is invalid.');
    }

    if (!expiresAt.isAfter(DateTime.now())) {
      await clearSession();
      return null;
    }

    return StoredSessionCredentials(token: token, expiresAt: expiresAt);
  }

  Future<void> clearSession() => _storage.delete(key: _sessionKey);
}
