part of 'deals_bloc.dart';

@immutable
sealed class DealsEvent {}

/// Starts a new list from page 1. An empty [query] loads all deals.
class OnFetchDeals extends DealsEvent {
  final String query;

  /// Used to get `distanceKm` for each deal; optional.
  final double? latitude;
  final double? longitude;

  /// Radius and price range.
  final SearchFilters filters;

  OnFetchDeals({
    this.query = '',
    this.latitude,
    this.longitude,
    this.filters = const SearchFilters(),
  });
}

/// Appends the next page to the current list (same query and location).
class OnLoadMoreDeals extends DealsEvent {}

/// Back to the initial (empty) state.
class OnResetDeals extends DealsEvent {}

/// Same query and location as the last fetch, but without the radius limit
/// ("show deals from everywhere").
class OnWidenDeals extends DealsEvent {}
