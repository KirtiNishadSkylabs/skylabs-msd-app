import 'package:dio/dio.dart';

import '../constants/app_strings.dart';
import 'failure.dart';

class ExceptionHandler {
  ExceptionHandler._();

  static Failure handle(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure(AppStrings.connectionTimeout);
      case DioExceptionType.connectionError:
        return const NetworkFailure(AppStrings.noInternet);
      case DioExceptionType.badCertificate:
        return const NetworkFailure(AppStrings.badCertificate);
      case DioExceptionType.cancel:
        return const UnknownFailure(AppStrings.requestCancelled);
      case DioExceptionType.badResponse:
        return ServerFailure(_messageFromResponse(e.response));
      case DioExceptionType.unknown:
        return const UnknownFailure(AppStrings.somethingWentWrong);
    }
  }

  static String _messageFromResponse(Response<dynamic>? response) {
    final body = response?.data;
    if (body is Map) {
      final error = body['error'];
      if (error is String && error.isNotEmpty) return error;
      if (error is Map && error['message'] is String) {
        return error['message'];
      }
    }
    final code = response?.statusCode ?? 0;
    if (code == 429) return AppStrings.tooManyRequests;
    if (code >= 500) return AppStrings.serverError;
    return AppStrings.somethingWentWrong;
  }
}
