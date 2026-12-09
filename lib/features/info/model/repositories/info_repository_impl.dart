import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../info_models.dart';
import 'info_repository.dart';

class InfoRepositoryImpl implements InfoRepository {
  final Dio _dio;

  InfoRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, AboutUsModel>> getAboutUs() => safeApiCall(
    () => _dio.get(Endpoints.aboutUs),
    (body) => AboutUsModel.fromJson(body['data'] as Map<String, dynamic>),
  );

  @override
  Future<Either<Failure, CareersModel>> getCareers() => safeApiCall(
    () => _dio.get(Endpoints.careers),
    (body) => CareersModel.fromJson(body['data'] as Map<String, dynamic>),
  );

  @override
  Future<Either<Failure, LegalPageModel>> getPrivacyPolicy() =>
      _page(Endpoints.privacyPage);

  @override
  Future<Either<Failure, LegalPageModel>> getTermsOfService() =>
      _page(Endpoints.termsPage);

  Future<Either<Failure, LegalPageModel>> _page(String path) => safeApiCall(
    () => _dio.get(path),
    (body) => LegalPageModel.fromJson(body['data'] as Map<String, dynamic>),
  );
}
