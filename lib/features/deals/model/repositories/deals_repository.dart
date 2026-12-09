import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_configs.dart';
import '../../../../core/error/failure.dart';
import '../../../../shared/models/paged_result.dart';
import '../../../../shared/models/search_filters.dart';
import '../deal_model.dart';

abstract class DealsRepository {
  /// Deals, optionally filtered by a text [query] (empty = all deals).
  /// Passing [latitude]/[longitude] makes the API return `distanceKm`.
  /// [filters] adds the radius and price range.
  Future<Either<Failure, PagedResult<DealModel>>> getDeals({
    String query = '',
    int page = 1,
    int pageSize = AppConfigs.defaultPageSize,
    double? latitude,
    double? longitude,
    SearchFilters filters = const SearchFilters(),
  });

  /// One deal by its slug (`/catalog/deals/{slug}`).
  Future<Either<Failure, DealModel>> getDeal(String slug);
}
