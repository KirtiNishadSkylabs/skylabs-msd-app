import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../shared/models/catalog_ref.dart';
import '../../../../shared/models/saved_item.dart';

abstract class CartRepository {
  /// `GET /cart`: the items in the signed-in user's cart.
  Future<Either<Failure, List<SavedItem>>> getItems();

  /// Adds [ref] to the signed-in user's cart. Two calls: `GET /cart` (makes
  /// sure the cart exists) then `POST /cart/items`.
  Future<Either<Failure, Unit>> addItem(CatalogRef ref, {int quantity = 1});

  /// `PATCH /cart/items/{itemId}` with the new quantity.
  Future<Either<Failure, Unit>> updateQuantity(String itemId, int quantity);

  /// `DELETE /cart/items/{itemId}`.
  Future<Either<Failure, Unit>> removeItem(String itemId);
}
