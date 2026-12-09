import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../../../shared/models/search_filters.dart';
import '../model/product_model.dart';
import '../model/repositories/products_repository.dart';

part 'products_event.dart';

part 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductsRepository productsRepository;

  // Remembered from the last fetch so "load more" asks for the same list.
  String _query = '';
  SearchFilters _filters = const SearchFilters();

  /// Bumped whenever the list is replaced, so a slow "load more" for an old
  /// list can't be appended to a new one.
  int _generation = 0;

  ProductsBloc({required this.productsRepository}) : super(ProductsInitial()) {
    // restartable: a newer fetch replaces an older one still in flight.
    on<OnFetchProducts>(_onFetch, transformer: restartable());
    // droppable: ignore extra scroll triggers while a page is loading.
    on<OnLoadMoreProducts>(_onLoadMore, transformer: droppable());
    on<OnResetProducts>((_, emit) {
      _generation++;
      emit(ProductsInitial());
    });
  }

  Future<void> _onFetch(
    OnFetchProducts event,
    Emitter<ProductsState> emit,
  ) async {
    _generation++;
    _query = event.query;
    _filters = event.filters;
    emit(ProductsLoading());

    final result = await productsRepository.getProducts(
      query: _query,
      filters: _filters,
    );

    result.match(
      (failure) => emit(ProductsError(failure.message)),
      (page) => emit(
        ProductsLoaded(
          query: _query,
          items: page.items,
          total: page.total,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    OnLoadMoreProducts event,
    Emitter<ProductsState> emit,
  ) async {
    final current = state;
    if (current is! ProductsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    final generation = _generation;
    emit(current.copyWith(isLoadingMore: true));

    final result = await productsRepository.getProducts(
      query: _query,
      page: current.page + 1,
      filters: _filters,
    );
    if (generation != _generation) return; // the list was replaced meanwhile

    result.match(
      (failure) => emit(
        current.copyWith(isLoadingMore: false, loadMoreError: failure.message),
      ),
      (page) => emit(
        ProductsLoaded(
          query: current.query,
          items: [...current.items, ...page.items],
          total: page.total,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }
}
