class RegisterRequestModel {
  const RegisterRequestModel({
    required this.email,
    required this.fullName,
    required this.password,
  });

  final String email;
  final String fullName;
  final String password;

  Map<String, dynamic> toJson() => {
    'email': email,
    'full_name': fullName,
    'password': password,
  };
}
