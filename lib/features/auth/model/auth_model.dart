/// Response of `POST /auth/otp/request`:
/// `{"data": {"message": "..."}, "error": null}`
class OtpResponseModel {
  final String message;

  const OtpResponseModel({required this.message});

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) =>
      OtpResponseModel(message: json['message'] as String? ?? '');
}

class UserModel {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final List<String> roles;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.roles = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    roles: (json['roles'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
  );
}

/// Response of `POST /auth/otp/verify`:
/// `{"data": {"accessToken": "...", "user": {...}}, "error": null}`
class VerifyOtpResponseModel {
  final String accessToken;
  final UserModel user;

  const VerifyOtpResponseModel({required this.accessToken, required this.user});

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) =>
      VerifyOtpResponseModel(
        accessToken: json['accessToken'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );
}

/// Response of `POST /auth/logout`: `{"data": {"message": "..."}, "error": null}`
class LogoutResponseModel {
  final String message;

  const LogoutResponseModel({required this.message});

  factory LogoutResponseModel.fromJson(Map<String, dynamic> json) =>
      LogoutResponseModel(message: json['message'] as String? ?? '');
}
