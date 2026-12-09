import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../../../core/constants/app_configs.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/models/search_filters.dart';
import '../../deals/model/deal_model.dart';
import '../../deals/model/repositories/deals_repository.dart';
import '../../products/model/product_model.dart';
import '../../products/model/repositories/products_repository.dart';

part 'search_panel_event.dart';

part 'search_panel_state.dart';

/// Powers the compact results panel shown while typing: a few deals (near the
/// user's chosen location, nearest first) and a few products. Separate from
/// DealsBloc / ProductsBloc, which hold the full, paginated results.
class SearchPanelBloc extends Bloc<SearchPanelEvent, SearchPanelState> {
  final DealsRepository dealsRepository;
  final ProductsRepository productsRepository;
  final Duration debounce;

  SearchPanelBloc({
    required this.dealsRepository,
    required this.productsRepository,
    this.debounce = const Duration(milliseconds: 350),
  }) : super(SearchPanelInitial()) {
    // restartable: only the latest text is searched.
    on<OnPanelQueryChanged>(_onQuery, transformer: restartable());
    on<OnPanelReset>((_, emit) => emit(SearchPanelInitial()));
  }

  Future<void> _onQuery(
    OnPanelQueryChanged event,
    Emitter<SearchPanelState> emit,
  ) async {
    final query = event.query.trim();
    if (query.length < AppConfigs.searchMinChars) {
      emit(SearchPanelInitial());
      return;
    }

    if (event.debounce) await Future<void>.delayed(debounce);
    emit(SearchPanelLoading());

    final lat = event.latitude;
    final lng = event.longitude;
    final hasPoint = lat != null && lng != null;

    final (dealsResult, productsResult) = await (
      dealsRepository.getDeals(
        query: query,
        pageSize: AppConfigs.searchPanelGroupSize,
        latitude: lat,
        longitude: lng,
        filters: event.filters,
      ),
      productsRepository.getProducts(
        query: query,
        pageSize: AppConfigs.searchPanelGroupSize,
        filters: event.filters,
      ),
    ).wait;

    if (dealsResult.isLeft() && productsResult.isLeft()) {
      emit(
        SearchPanelError(
          dealsResult.match(
            (f) => f.message,
            (_) => AppStrings.somethingWentWrong,
          ),
        ),
      );
      return;
    }

    final dealsPage = dealsResult.toNullable();
    final products = productsResult.toNullable();
    final fetched = dealsPage?.items ?? const <DealModel>[];

    // The API already limits deals to the radius; keep nearest first.
    final deals = [...fetched]
      ..sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));

    emit(
      SearchPanelLoaded(
        query: query,
        deals: deals.take(AppConfigs.searchPanelGroupSize).toList(),
        products: products?.items ?? const [],
        totalCount: (dealsPage?.total ?? 0) + (products?.total ?? 0),
        noDealsNearby:
            hasPoint && event.filters.radiusKm != null && deals.isEmpty,
        radiusKm: hasPoint ? event.filters.radiusKm : null,
      ),
    );
  }
}
