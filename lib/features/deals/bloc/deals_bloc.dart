import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../model/deal_model.dart';
import '../../../shared/models/search_filters.dart';
import '../model/repositories/deals_repository.dart';

part 'deals_event.dart';

part 'deals_state.dart';

class DealsBloc extends Bloc<DealsEvent, DealsState> {
  final DealsRepository dealsRepository;

  // Remembered from the last fetch so "load more" asks for the same list.
  String _query = '';
  double? _latitude;
  double? _longitude;
  SearchFilters _filters = const SearchFilters();

  /// Bumped whenever the list is replaced, so a slow "load more" for an old
  /// list can't be appended to a new one.
  int _generation = 0;

  DealsBloc({required this.dealsRepository}) : super(DealsInitial()) {
    // restartable: a newer fetch replaces an older one still in flight.
    on<OnFetchDeals>(_onFetch, transformer: restartable());
    // droppable: ignore extra scroll triggers while a page is loading.
    on<OnLoadMoreDeals>(_onLoadMore, transformer: droppable());
    on<OnWidenDeals>(
      (_, emit) => _fetch(emit, filters: _filters.withRadius(null)),
      transformer: restartable(),
    );
    on<OnResetDeals>((_, emit) {
      _generation++;
      emit(DealsInitial());
    });
  }

  Future<void> _onFetch(OnFetchDeals event, Emitter<DealsState> emit) {
    _query = event.query;
    _latitude = event.latitude;
    _longitude = event.longitude;
    return _fetch(emit, filters: event.filters);
  }

  Future<void> _fetch(
    Emitter<DealsState> emit, {
    required SearchFilters filters,
  }) async {
    _generation++;
    _filters = filters;
    emit(DealsLoading());

    final result = await dealsRepository.getDeals(
      query: _query,
      latitude: _latitude,
      longitude: _longitude,
      filters: _filters,
    );

    result.match(
      (failure) => emit(DealsError(failure.message)),
      (page) => emit(
        DealsLoaded(
          query: _query,
          items: page.items,
          filters: _filters,
          total: page.total,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    OnLoadMoreDeals event,
    Emitter<DealsState> emit,
  ) async {
    final current = state;
    if (current is! DealsLoaded || !current.hasMore || current.isLoadingMore) {
      return;
    }

    final generation = _generation;
    emit(current.copyWith(isLoadingMore: true));

    final result = await dealsRepository.getDeals(
      query: _query,
      page: current.page + 1,
      latitude: _latitude,
      longitude: _longitude,
      filters: _filters,
    );
    if (generation != _generation) return; // the list was replaced meanwhile

    result.match(
      (failure) => emit(
        current.copyWith(isLoadingMore: false, loadMoreError: failure.message),
      ),
      (page) => emit(
        DealsLoaded(
          query: current.query,
          items: [...current.items, ...page.items],
          filters: current.filters,
          total: page.total,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }
}
