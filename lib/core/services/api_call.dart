import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../constants/app_strings.dart';
import '../error/exception_handler.dart';
import '../error/failure.dart';

/// Runs [request] and turns the `{ data, error, meta? }` envelope into an
/// `Either`. [parse] receives the whole response body, so it can read both
/// `data` and `meta`. Any network, HTTP or parsing problem becomes a [Failure].
Future<Either<Failure, T>> safeApiCall<T>(
  Future<Response<dynamic>> Function() request,
  T Function(Map<String, dynamic> body) parse,
) async {
  try {
    final response = await request();
    final body = response.data;
    if (body is Map<String, dynamic> &&
        body['error'] == null &&
        body['data'] != null) {
      return Right(parse(body));
    }
    return const Left(ServerFailure(AppStrings.somethingWentWrong));
  } on DioException catch (e) {
    return Left(ExceptionHandler.handle(e));
  } catch (_) {
    // Includes malformed responses (e.g. missing/mistyped fields).
    return const Left(UnknownFailure(AppStrings.somethingWentWrong));
  }
}

/// Like [safeApiCall] for calls whose response body is not needed (add to cart,
/// remove from wishlist, ...). Any 2xx without an `error` counts as success.
Future<Either<Failure, Unit>> safeApiAction(
  Future<Response<dynamic>> Function() request,
) async {
  try {
    final response = await request();
    final body = response.data;
    if (body is Map && body['error'] != null) {
      return const Left(ServerFailure(AppStrings.somethingWentWrong));
    }
    return const Right(unit);
  } on DioException catch (e) {
    return Left(ExceptionHandler.handle(e));
  } catch (_) {
    return const Left(UnknownFailure(AppStrings.somethingWentWrong));
  }
}
