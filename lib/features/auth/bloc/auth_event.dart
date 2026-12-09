part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

/// Requests an OTP (also used for "Resend").
class OnLogin extends AuthEvent {
  /// Email address or phone number.
  final String identifier;

  OnLogin({required this.identifier});
}

class OnVerifyOtp extends AuthEvent {
  final String identifier;
  final String otp;

  OnVerifyOtp({required this.identifier, required this.otp});
}

class OnLogout extends AuthEvent {}
