import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../core/utils/json_utils.dart';
import '../category_model.dart';
import 'categories_repository.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  final Dio _dio;

  CategoriesRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, List<CategoryModel>>> getCategories() => safeApiCall(
    () => _dio.get(Endpoints.categories),
    (body) => parseList(body['data'], CategoryModel.fromJson),
  );

  @override
  Future<Either<Failure, CategoryModel>> getCategory(String slug) =>
      safeApiCall(
        () => _dio.get(Endpoints.categoryBySlug(slug)),
        (body) => CategoryModel.fromJson(body['data'] as Map<String, dynamic>),
      );
}
