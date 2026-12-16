import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/endpoints.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../core/services/local_storage.dart';
import '../../../../core/services/session_service.dart';
import '../../../../core/services/token_refresher.dart';
import '../auth_model.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final LocalStorage _storage;

  AuthRepositoryImpl({Dio? dio, LocalStorage? storage})
    : _dio = dio ?? ApiBaseClient().client,
      _storage = storage ?? LocalStorage();

  @override
  Future<Either<Failure, OtpResponseModel>> login({
    required String identifier,
    String purpose = 'login',
  }) {
    return _post(Endpoints.otp, {
      'identifier': identifier,
      'purpose': purpose,
    }, OtpResponseModel.fromJson);
  }

  @override
  Future<Either<Failure, VerifyOtpResponseModel>> verifyOtp({
    required String identifier,
    required String otp,
  }) async {
    // The refresh token comes back as an HttpOnly `Set-Cookie`, so the
    // response headers are read here, before they are lost.
    String? refreshToken;
    final result = await safeApiCall(
      () async {
        final res = await _dio.post(
          Endpoints.verifyOtp,
          data: {'identifier': identifier, 'otp': otp},
        );
        refreshToken = TokenRefresher.cookieValue(
          res.headers['set-cookie'],
          TokenRefresher.refreshCookie,
        );
        return res;
      },
      (json) =>
          VerifyOtpResponseModel.fromJson(json['data'] as Map<String, dynamic>),
    );

    return result.match((failure) async => Left(failure), (response) async {
      try {
        await _storage.saveString(
          StorageKeys.accessToken,
          response.accessToken,
        );
        final rt = refreshToken;
        if (rt != null) {
          await _storage.saveString(StorageKeys.refreshToken, rt);
        }
        // await _storage.saveStringList(StorageKeys.roles, response.user.roles);
        return Right(response);
      } catch (_) {
        return const Left(UnknownFailure(AppStrings.sessionSaveFailed));
      }
    });
  }

  @override
  Future<Either<Failure, LogoutResponseModel>> logout() async {
    try {
      final token = await _storage.getString(StorageKeys.accessToken);
      return await _post(
        Endpoints.logout,
        const {},
        LogoutResponseModel.fromJson,
        options: token == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } finally {
      // Local logout must not depend on the network.
      await SessionService(storage: _storage).clear();
    }
  }

  /// POSTs [body] and parses the `data` object of `{data, error}` with [parse].
  Future<Either<Failure, T>> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse, {
    Options? options,
  }) => safeApiCall(
    () => _dio.post(path, data: body, options: options),
    (json) => parse(json['data'] as Map<String, dynamic>),
  );
}
