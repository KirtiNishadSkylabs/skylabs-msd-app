import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../core/utils/json_utils.dart';
import '../home_hero_slide.dart';
import '../home_tag_section.dart';
import 'home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final Dio _dio;

  HomeRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, List<HomeHeroSlide>>> getHomeHero({String? state}) =>
      safeApiCall(
        () => _dio.get(
          Endpoints.homeHero,
          queryParameters: {
            if (state != null && state.trim().isNotEmpty) 'state': state.trim(),
          },
        ),
        (body) => HomeHeroSlide.parseAll(body['data']?['slides']),
      );

  @override
  Future<Either<Failure, List<HomeTagSection>>> getHomeTagSections({
    String? state,
  }) => safeApiCall(
    () => _dio.get(
      Endpoints.homeTagSections,
      queryParameters: {
        if (state != null && state.trim().isNotEmpty) 'state': state.trim(),
      },
    ),
    (body) => parseList(body['data'], HomeTagSection.fromJson),
  );
}
