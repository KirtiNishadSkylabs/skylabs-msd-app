import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_configs.dart';
import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../checkout/model/order.dart';
import '../account_profile.dart';
import '../dashboard_summary.dart';
import 'account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  final Dio _dio;

  AccountRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, AccountProfile>> getProfile() => safeApiCall(
    () => _dio.get(Endpoints.me),
    (body) => AccountProfile.fromJson(body['data'] as Map<String, dynamic>),
  );

  @override
  Future<Either<Failure, DashboardSummary>> getDashboardSummary() =>
      safeApiCall(
        () => _dio.get(Endpoints.dashboardSummary),
        (body) =>
            DashboardSummary.fromJson(body['data'] as Map<String, dynamic>),
      );

  @override
  Future<Either<Failure, List<PlacedOrder>>> getOrders() => safeApiCall(
    () => _dio.get(
      Endpoints.myOrders,
      queryParameters: {'pageSize': AppConfigs.ordersPageSize},
    ),
    (body) => PlacedOrder.listFromData(body['data']),
  );

  @override
  Future<Either<Failure, Unit>> sendSupportRequest({
    required String subject,
    required String message,
  }) {
    return safeApiCall(
      () => _dio.post(
        Endpoints.support,
        data: {'subject': subject, 'message': message},
      ),
      (_) => unit,
    );
  }
}
