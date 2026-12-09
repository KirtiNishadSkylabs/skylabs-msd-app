import '../../core/constants/app_configs.dart';

/// Filters of the search screen, shared by every catalog request it makes.
///
/// To add a filter: add a field here (and to [_copy], `==`), include it in
/// [dealParams] / [productParams] for the endpoints that support it, and add
/// its control to the filter sheet. Blocs, repositories and the screen pass
/// the whole object along, so nothing else changes.
///
/// The location is not stored here: it is a separate point (latitude and
/// longitude) that [radiusKm] is measured around.
class SearchFilters {
  /// Only deals within this many km of the location (null = no limit).
  final int? radiusKm;
  final double? minPrice;
  final double? maxPrice;

  /// Category picked from the suggestions; [subcategoryId] narrows it further.
  /// Both deals and products accept them (`categoryId`, `subcategoryId`).
  final String? categoryId;
  final String? subcategoryId;

  /// Name of the picked (sub)category, only for showing the chip.
  final String? categoryLabel;

  const SearchFilters({
    this.radiusKm,
    this.minPrice,
    this.maxPrice,
    this.categoryId,
    this.subcategoryId,
    this.categoryLabel,
  });

  /// What the search screen starts with: the default radius, any price, any
  /// category.
  static const initial = SearchFilters(radiusKm: AppConfigs.searchRadiusKm);

  SearchFilters withRadius(int? radiusKm) =>
      _copy(radiusKm: radiusKm, minPrice: minPrice, maxPrice: maxPrice);

  SearchFilters withPrice({double? min, double? max}) =>
      _copy(radiusKm: radiusKm, minPrice: min, maxPrice: max);

  /// Pick a category (and optionally one of its sub-categories); no
  /// arguments clears it.
  SearchFilters withCategory({
    String? categoryId,
    String? subcategoryId,
    String? label,
  }) => SearchFilters(
    radiusKm: radiusKm,
    minPrice: minPrice,
    maxPrice: maxPrice,
    categoryId: categoryId,
    subcategoryId: subcategoryId,
    categoryLabel: label,
  );

  // Keeps the category; the other filters are passed explicitly.
  SearchFilters _copy({
    required int? radiusKm,
    required double? minPrice,
    required double? maxPrice,
  }) => SearchFilters(
    radiusKm: radiusKm,
    minPrice: minPrice,
    maxPrice: maxPrice,
    categoryId: categoryId,
    subcategoryId: subcategoryId,
    categoryLabel: categoryLabel,
  );

  bool get hasPrice => minPrice != null || maxPrice != null;

  bool get hasCategory => categoryId != null || subcategoryId != null;

  /// Filters of the filter sheet changed from [initial] (for the badge). The
  /// category has its own chip and is not counted.
  int get activeCount =>
      (radiusKm != initial.radiusKm ? 1 : 0) + (hasPrice ? 1 : 0);

  /// Query parameters for /catalog/deals. [hasPoint]: a location is known;
  /// a radius means nothing without one.
  Map<String, dynamic> dealParams({required bool hasPoint}) => {
    if (hasPoint && radiusKm != null) 'radiusKm': radiusKm,
    ..._sharedParams,
  };

  /// Query parameters for /catalog/products: not location bound, so no radius.
  Map<String, dynamic> get productParams => _sharedParams;

  Map<String, dynamic> get _sharedParams => {
    if (minPrice != null) 'minPrice': _num(minPrice!),
    if (maxPrice != null) 'maxPrice': _num(maxPrice!),
    if (categoryId != null) 'categoryId': categoryId,
    if (subcategoryId != null) 'subcategoryId': subcategoryId,
  };

  static num _num(double v) => v == v.roundToDouble() ? v.round() : v;

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.radiusKm == radiusKm &&
      other.minPrice == minPrice &&
      other.maxPrice == maxPrice &&
      other.categoryId == categoryId &&
      other.subcategoryId == subcategoryId;

  @override
  int get hashCode =>
      Object.hash(radiusKm, minPrice, maxPrice, categoryId, subcategoryId);
}
