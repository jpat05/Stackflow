import '../../domain/entities/app_user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String email;
  final String fullName;
  final UserRole role;
  final UserStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: _parseRole(json['role'] as String),
      status: _parseStatus(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  AppUser toEntity() => AppUser(
    id: id,
    email: email,
    fullName: fullName,
    role: role,
    status: status,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'full_name': fullName,
    'role': role.name,
    'status': status.name,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  static UserRole _parseRole(String value) => switch (value) {
    'member' => UserRole.member,
    'librarian' => UserRole.librarian,
    'admin' => UserRole.admin,
    _ => throw FormatException('Unknown Atrium user role: $value'),
  };

  static UserStatus _parseStatus(String value) => switch (value) {
    'active' => UserStatus.active,
    'suspended' => UserStatus.suspended,
    'inactive' => UserStatus.inactive,
    _ => throw FormatException('Unknown Atrium user status: $value'),
  };
}
