import '../../domain/entities/session.dart';
import 'user_model.dart';

class SessionModel {
  const SessionModel({
    required this.token,
    required this.tokenType,
    required this.expiresAt,
    required this.user,
  });

  final String token;
  final String tokenType;
  final DateTime expiresAt;
  final UserModel user;

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final tokenType = json['token_type'] as String;
    if (tokenType != 'Bearer') {
      throw FormatException('Unsupported Atrium token type: $tokenType');
    }

    return SessionModel(
      token: json['token'] as String,
      tokenType: tokenType,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Session toEntity() =>
      Session(token: token, expiresAt: expiresAt, user: user.toEntity());
}
