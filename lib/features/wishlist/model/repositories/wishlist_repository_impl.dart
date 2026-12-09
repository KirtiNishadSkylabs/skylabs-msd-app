import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../shared/models/catalog_ref.dart';
import '../../../../shared/models/saved_item.dart';
import 'wishlist_repository.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final Dio _dio;

  WishlistRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, List<SavedItem>>> getItems() => safeApiCall(
    () => _dio.get(Endpoints.wishlist),
    (body) => SavedItem.listFrom(body['data']),
  );

  @override
  Future<Either<Failure, Unit>> add(CatalogRef ref) => safeApiAction(
    () => _dio.post(Endpoints.wishlist, data: ref.wishlistBody),
  );

  @override
  Future<Either<Failure, Unit>> remove(CatalogRef ref) => safeApiAction(
    () => _dio.delete(switch (ref.kind) {
      CatalogKind.deal => Endpoints.wishlistDeal(ref.id),
      CatalogKind.product => Endpoints.wishlistProduct(ref.id),
    }),
  );

  @override
  Future<Either<Failure, bool>> isWishlisted(CatalogRef ref) => safeApiCall(
    () => _dio.get(switch (ref.kind) {
      CatalogKind.deal => Endpoints.wishlistCheckDeal(ref.id),
      CatalogKind.product => Endpoints.wishlistCheckProduct(ref.id),
    }),
    (body) => _asBool(body['data']),
  );

  /// `data` is a bool, or an object holding one (`{wishlisted: true}`).
  static bool _asBool(Object? data) {
    if (data is bool) return data;
    if (data is Map) return data.values.any((v) => v == true);
    return false;
  }
}
