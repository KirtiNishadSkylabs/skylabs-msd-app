part of 'search_panel_bloc.dart';

@immutable
sealed class SearchPanelState {}

final class SearchPanelInitial extends SearchPanelState {}

final class SearchPanelLoading extends SearchPanelState {}

final class SearchPanelLoaded extends SearchPanelState {
  final String query;

  /// Up to 4, nearest first, only within the search radius.
  final List<DealModel> deals;
  final List<ProductModel> products;

  /// Deals + products matching on the server (for "Show all results").
  final int totalCount;

  /// A location is set but no deal is within the radius.
  final bool noDealsNearby;

  /// Radius the deals were limited to (null = none, or no location).
  final int? radiusKm;

  SearchPanelLoaded({
    required this.query,
    required this.deals,
    required this.products,
    required this.totalCount,
    required this.noDealsNearby,
    this.radiusKm,
  });
}

final class SearchPanelError extends SearchPanelState {
  final String message;

  SearchPanelError(this.message);
}
