import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_configs.dart';
import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../shared/models/paged_result.dart';
import '../../../../shared/models/search_filters.dart';
import '../product_model.dart';
import 'products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  final Dio _dio;

  ProductsRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, PagedResult<ProductModel>>> getProducts({
    String query = '',
    int page = 1,
    int pageSize = AppConfigs.defaultPageSize,
    SearchFilters filters = const SearchFilters(),
  }) {
    return safeApiCall(
      () => _dio.get(
        Endpoints.products,
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          if (query.trim().isNotEmpty) 'search': query.trim(),
          ...filters.productParams,
        },
      ),
      (body) => PagedResult.fromBody(body, ProductModel.fromJson),
    );
  }

  @override
  Future<Either<Failure, ProductModel>> getProduct(String slug) => safeApiCall(
    () => _dio.get(Endpoints.productBySlug(slug)),
    (body) => ProductModel.fromJson(body['data'] as Map<String, dynamic>),
  );
}
