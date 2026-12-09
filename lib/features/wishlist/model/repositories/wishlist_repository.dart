import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../shared/models/catalog_ref.dart';
import '../../../../shared/models/saved_item.dart';

abstract class WishlistRepository {
  /// `GET /wishlist`.
  Future<Either<Failure, List<SavedItem>>> getItems();

  /// `POST /wishlist`.
  Future<Either<Failure, Unit>> add(CatalogRef ref);

  /// `DELETE /wishlist/{dealId}` or `/wishlist/product/{productId}`.
  Future<Either<Failure, Unit>> remove(CatalogRef ref);

  /// `GET /wishlist/check/{dealId}` or `/wishlist/check/product/{productId}`.
  Future<Either<Failure, bool>> isWishlisted(CatalogRef ref);
}
