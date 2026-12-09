part of 'auth_bloc.dart';

@immutable
sealed class AuthState {}

final class AuthInitial extends AuthState {}

// --- Request OTP (and resend) ---
final class AuthLoading extends AuthState {}

final class AuthSuccess extends AuthState {
  final OtpResponseModel response;

  AuthSuccess(this.response);
}

final class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}

// --- Verify OTP (separate states so the login screen under the OTP screen
// doesn't react to them) ---
final class OtpVerifyLoading extends AuthState {}

final class OtpVerified extends AuthState {
  final VerifyOtpResponseModel response;

  OtpVerified(this.response);
}

final class OtpVerifyError extends AuthState {
  final String message;

  OtpVerifyError(this.message);
}

// --- Logout ---
final class LogoutLoading extends AuthState {}

/// Emitted once the local session is cleared (even if the API call failed).
final class LoggedOut extends AuthState {}
