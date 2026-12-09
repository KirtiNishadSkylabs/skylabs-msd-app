part of 'products_bloc.dart';

@immutable
sealed class ProductsEvent {}

/// Starts a new list from page 1. An empty [query] loads all products.
class OnFetchProducts extends ProductsEvent {
  final String query;

  /// Price range (the radius does not apply to products).
  final SearchFilters filters;

  OnFetchProducts({this.query = '', this.filters = const SearchFilters()});
}

/// Appends the next page to the current list (same query).
class OnLoadMoreProducts extends ProductsEvent {}

/// Back to the initial (empty) state.
class OnResetProducts extends ProductsEvent {}
