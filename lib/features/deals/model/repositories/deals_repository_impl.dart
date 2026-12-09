import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_configs.dart';
import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../shared/models/paged_result.dart';
import '../../../../shared/models/search_filters.dart';
import '../deal_model.dart';
import 'deals_repository.dart';

class DealsRepositoryImpl implements DealsRepository {
  final Dio _dio;

  DealsRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, PagedResult<DealModel>>> getDeals({
    String query = '',
    int page = 1,
    int pageSize = AppConfigs.defaultPageSize,
    double? latitude,
    double? longitude,
    SearchFilters filters = const SearchFilters(),
  }) {
    return safeApiCall(
      () => _dio.get(
        Endpoints.deals,
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          if (query.trim().isNotEmpty) 'search': query.trim(),
          if (latitude != null && longitude != null) ...{
            'latitude': latitude,
            'longitude': longitude,
          },
          ...filters.dealParams(
            hasPoint: latitude != null && longitude != null,
          ),
        },
      ),
      (body) => PagedResult.fromBody(body, DealModel.fromJson),
    );
  }

  @override
  Future<Either<Failure, DealModel>> getDeal(String slug) => safeApiCall(
    () => _dio.get(Endpoints.dealBySlug(slug)),
    (body) => DealModel.fromJson(body['data'] as Map<String, dynamic>),
  );
}
