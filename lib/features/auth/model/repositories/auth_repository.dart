import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../auth_model.dart';

abstract class AuthRepository {
  /// Requests an OTP for an email or phone [identifier].
  Future<Either<Failure, OtpResponseModel>> login({
    required String identifier,
    String purpose = 'login',
  });

  /// Logs out on the server (best effort) and always clears the local session.
  Future<Either<Failure, LogoutResponseModel>> logout();

  /// Verifies the [otp] and, on success, stores the access token and roles.
  Future<Either<Failure, VerifyOtpResponseModel>> verifyOtp({
    required String identifier,
    required String otp,
  });
}
