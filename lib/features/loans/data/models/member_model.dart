import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/loan.dart';

class MemberModel {
  const MemberModel({
    required this.id,
    required this.fullName,
    required this.status,
  });

  final int id;
  final String fullName;
  final UserStatus status;

  factory MemberModel.fromJson(Map<String, dynamic> json) => MemberModel(
    id: json['id'] as int,
    fullName: json['full_name'] as String,
    status: _parseStatus(json['status'] as String),
  );

  LoanMember toEntity() =>
      LoanMember(id: id, fullName: fullName, status: status);

  static UserStatus _parseStatus(String value) => switch (value) {
    'active' => UserStatus.active,
    'suspended' => UserStatus.suspended,
    'inactive' => UserStatus.inactive,
    _ => throw FormatException('Unknown Atrium user status: $value'),
  };
}
