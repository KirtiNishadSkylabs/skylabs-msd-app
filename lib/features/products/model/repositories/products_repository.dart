import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_configs.dart';
import '../../../../core/error/failure.dart';
import '../../../../shared/models/paged_result.dart';
import '../../../../shared/models/search_filters.dart';
import '../product_model.dart';

abstract class ProductsRepository {
  /// Products, optionally filtered by a text [query] (empty = all products).
  Future<Either<Failure, PagedResult<ProductModel>>> getProducts({
    String query = '',
    int page = 1,
    int pageSize = AppConfigs.defaultPageSize,
    SearchFilters filters = const SearchFilters(),
  });

  /// One product by its slug (`/catalog/products/{slug}`).
  Future<Either<Failure, ProductModel>> getProduct(String slug);
}
