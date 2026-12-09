import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../../../../shared/models/catalog_ref.dart';
import '../../../../shared/models/saved_item.dart';
import 'cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final Dio _dio;

  CartRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, List<SavedItem>>> getItems() => safeApiCall(
    () => _dio.get(Endpoints.cart),
    (body) => SavedItem.listFrom(body['data']),
  );

  @override
  Future<Either<Failure, Unit>> addItem(
    CatalogRef ref, {
    int quantity = 1,
  }) async {
    final cart = await safeApiAction(() => _dio.get(Endpoints.cart));
    if (cart.isLeft()) return cart;
    return safeApiAction(
      () => _dio.post(Endpoints.cartItems, data: ref.cartBody(quantity)),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateQuantity(String itemId, int quantity) =>
      safeApiAction(
        () => _dio.patch(
          Endpoints.cartItem(itemId),
          data: {'quantity': quantity},
        ),
      );

  @override
  Future<Either<Failure, Unit>> removeItem(String itemId) =>
      safeApiAction(() => _dio.delete(Endpoints.cartItem(itemId)));
}
