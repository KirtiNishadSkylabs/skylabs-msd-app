part of 'products_bloc.dart';

@immutable
sealed class ProductsState {}

final class ProductsInitial extends ProductsState {}

/// First page is loading.
final class ProductsLoading extends ProductsState {}

/// [items] holds every page loaded so far.
final class ProductsLoaded extends ProductsState {
  final String query;
  final List<ProductModel> items;

  /// Total number of products on the server for this query.
  final int total;

  /// Last page loaded.
  final int page;
  final bool hasMore;

  /// The next page is being fetched.
  final bool isLoadingMore;

  /// Message when fetching the next page failed (the list is kept).
  final String? loadMoreError;

  ProductsLoaded({
    required this.query,
    required this.items,
    required this.total,
    required this.page,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  ProductsLoaded copyWith({bool? isLoadingMore, String? loadMoreError}) =>
      ProductsLoaded(
        query: query,
        items: items,
        total: total,
        page: page,
        hasMore: hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: loadMoreError,
      );
}

final class ProductsError extends ProductsState {
  final String message;

  ProductsError(this.message);
}
