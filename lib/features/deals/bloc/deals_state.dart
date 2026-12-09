part of 'deals_bloc.dart';

@immutable
sealed class DealsState {}

final class DealsInitial extends DealsState {}

/// First page is loading.
final class DealsLoading extends DealsState {}

/// [items] holds every page loaded so far.
final class DealsLoaded extends DealsState {
  final String query;
  final List<DealModel> items;

  /// Filters the list was fetched with.
  final SearchFilters filters;

  /// Total number of deals on the server for this query.
  final int total;

  /// Last page loaded.
  final int page;
  final bool hasMore;

  /// The next page is being fetched.
  final bool isLoadingMore;

  /// Message when fetching the next page failed (the list is kept).
  final String? loadMoreError;

  DealsLoaded({
    required this.query,
    required this.items,
    this.filters = const SearchFilters(),
    required this.total,
    required this.page,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  DealsLoaded copyWith({bool? isLoadingMore, String? loadMoreError}) =>
      DealsLoaded(
        query: query,
        items: items,
        filters: filters,
        total: total,
        page: page,
        hasMore: hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: loadMoreError,
      );
}

final class DealsError extends DealsState {
  final String message;

  DealsError(this.message);
}
