import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/routing/routes_name.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../detail/widgets/catalog_card_actions.dart';
import '../../../core/widgets/catalog_item_card.dart';
import '../../../core/widgets/paginated_list_view.dart';
import '../../../core/widgets/location_listener.dart';
import '../../../core/widgets/count_badge.dart';
import '../../../shared/bloc/nav_counts_cubit.dart';
import '../../deals/bloc/deals_bloc.dart';
import '../../deals/model/repositories/deals_repository.dart';
import '../../location/bloc/location_bloc.dart';
import '../../location/bloc/place_search_bloc.dart';
import '../../location/model/repositories/location_repository.dart';
import '../../products/bloc/products_bloc.dart';
import '../../products/model/repositories/products_repository.dart';
import '../../location/model/user_location.dart';
import '../../../shared/models/search_filters.dart';
import '../bloc/search_filters_cubit.dart';
import '../../categories/bloc/category_detail_bloc.dart';
import '../../categories/model/repositories/categories_repository.dart';
import '../model/category_match.dart';
import '../widgets/subcategory_chips.dart';
import '../bloc/search_location_cubit.dart';
import '../bloc/search_panel_bloc.dart';
import '../widgets/location_picker.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/search_filter_sheet.dart';
import '../widgets/search_location_bar.dart';
import '../widgets/search_panel.dart';

/// Search: type to get a compact panel (categories, deals near the chosen
/// location, products); "Show all results" opens the full, paginated lists.
/// The location can be changed to any city from the panel itself.
///
/// Every bloc widget lives inside the [Scaffold], not around it.
class SearchScreen extends StatelessWidget {
  /// Set when opened from the Categories tab: starts with the category's
  /// results already showing.
  final SearchCategoryArgs? category;

  const SearchScreen({super.key, this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.searchTitle),
        actions: const [SavedItemsActions()],
      ),
      body: MultiBlocProvider(
        // Screen-local blocs; Deals / Products / Location / Categories are
        // app-wide (see main.dart).
        providers: [
          BlocProvider(create: (_) => SearchLocationCubit()),
          BlocProvider(
            create: (_) => SearchFiltersCubit(
              category == null
                  ? null
                  : SearchFilters.initial.withCategory(
                      categoryId: category!.categoryId,
                      subcategoryId: category!.subcategoryId,
                      label: category!.label,
                    ),
            ),
          ),
          BlocProvider(
            create: (context) => CategoryDetailBloc(
              categoriesRepository: context.read<CategoriesRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => SearchPanelBloc(
              dealsRepository: context.read<DealsRepository>(),
              productsRepository: context.read<ProductsRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => PlaceSearchBloc(
              locationRepository: context.read<LocationRepository>(),
            ),
          ),
        ],
        child: LocationListener(child: _SearchBody(category: category)),
      ),
    );
  }
}

/// A category (and optionally one sub-category) to search in, by id.
class SearchCategoryArgs {
  final String categoryId;
  final String? subcategoryId;

  /// Shown on the filter chip: the sub-category name, else the category's.
  final String label;

  /// Slug of the top-level category, to load its sub-category chips.
  final String categorySlug;

  const SearchCategoryArgs({
    required this.categoryId,
    this.subcategoryId,
    required this.label,
    required this.categorySlug,
  });
}

class _SearchBody extends StatefulWidget {
  final SearchCategoryArgs? category;

  const _SearchBody({this.category});

  @override
  State<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends State<_SearchBody> {
  final _controller = TextEditingController();

  // Captured here because `context` can't be used inside dispose().
  late final DealsBloc _dealsBloc;
  late final ProductsBloc _productsBloc;

  /// False -> the compact panel, true -> the full results.
  bool _hasSearched = false;

  /// True -> the location step replaces the panel / results.
  bool _choosingLocation = false;

  @override
  void initState() {
    super.initState();
    _dealsBloc = context.read<DealsBloc>();
    _productsBloc = context.read<ProductsBloc>();

    final category = widget.category;
    if (category != null) {
      // Opened for a category: show its results straight away.
      context.read<CategoryDetailBloc>().add(
        OnLoadCategoryDetail(category.categorySlug),
      );
      _hasSearched = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _search();
      });
    }
  }

  @override
  void dispose() {
    // The blocs are shared app-wide: don't leave search results behind for the
    // next screen that uses them.
    _dealsBloc.add(OnResetDeals());
    _productsBloc.add(OnResetProducts());
    _controller.dispose();
    super.dispose();
  }

  /// Coordinates searched around: the place picked on this screen, otherwise
  /// the current location; null while neither is known.
  ({double latitude, double longitude})? get _point {
    final picked = context.read<SearchLocationCubit>().state;
    final state = context.read<LocationBloc>().state;
    final location =
        picked ?? (state is LocationLoaded ? state.location : null);
    return location == null
        ? null
        : (latitude: location.latitude, longitude: location.longitude);
  }

  /// The chosen filters; a radius means nothing without a location.
  SearchFilters _filtersFor(({double latitude, double longitude})? point) {
    final filters = context.read<SearchFiltersCubit>().state;
    return point == null ? filters.withRadius(null) : filters;
  }

  /// Fetches the compact panel for the current text.
  void _refreshPanel({bool debounce = true}) {
    final point = _point;
    context.read<SearchPanelBloc>().add(
      OnPanelQueryChanged(
        query: _controller.text,
        latitude: point?.latitude,
        longitude: point?.longitude,
        filters: _filtersFor(point),
        debounce: debounce,
      ),
    );
  }

  /// Fetches the full deals and products lists. Empty text = everything.
  void _search([String? text]) {
    if (text != null) {
      _controller.text = text;
      _controller.selection = TextSelection.collapsed(offset: text.length);
    }
    FocusScope.of(context).unfocus();

    final query = _controller.text.trim();
    final point = _point;

    context.read<DealsBloc>().add(
      OnFetchDeals(
        query: query,
        latitude: point?.latitude,
        longitude: point?.longitude,
        filters: _filtersFor(point),
      ),
    );
    context.read<ProductsBloc>().add(
      OnFetchProducts(query: query, filters: _filtersFor(point)),
    );
    setState(() {
      _hasSearched = true;
      _choosingLocation = false;
    });
  }

  /// A category (or sub-category) row was tapped: show everything in it,
  /// through the category filter, not through the text search.
  void _selectCategory(CategoryMatch match) {
    FocusScope.of(context).unfocus();
    _controller.clear();
    final cubit = context.read<SearchFiltersCubit>();
    final filters = cubit.state.withCategory(
      categoryId: match.parent?.id ?? match.category.id,
      subcategoryId: match.parent == null ? null : match.category.id,
      label: match.category.name,
    );
    // Load the category with its sub-categories (for the chips).
    context.read<CategoryDetailBloc>().add(
      OnLoadCategoryDetail((match.parent ?? match.category).slug),
    );
    if (filters == cubit.state) return _search(); // same category again
    setState(() {
      _hasSearched = true;
      _choosingLocation = false;
    });
    cubit.apply(filters); // its listener runs the search
  }

  void _clear() {
    context.read<DealsBloc>().add(OnResetDeals());
    context.read<ProductsBloc>().add(OnResetProducts());
    setState(() => _hasSearched = false);
  }

  void _startChoosingLocation() => setState(() => _choosingLocation = true);

  Future<void> _openFilters() async {
    final cubit = context.read<SearchFiltersCubit>();
    final text = searchLocationText(
      context.read<SearchLocationCubit>().state,
      context.read<LocationBloc>().state,
    );
    final result = await showSearchFilterSheet(
      context,
      filters: cubit.state,
      locationText: text,
      onChangeLocation: _startChoosingLocation,
    );
    if (result != null) cubit.apply(result);
  }

  /// The location or a filter changed: search again.
  void _rerun() {
    if (_hasSearched) {
      _search();
    } else {
      _refreshPanel(debounce: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // A place picked (or reset to current) on this screen.
        BlocListener<SearchLocationCubit, UserLocation?>(
          listener: (_, _) => _rerun(),
        ),
        // The current location arrived or moved; only matters while no place
        // is picked, and a repeated identical state is ignored.
        // A filter was changed.
        BlocListener<SearchFiltersCubit, SearchFilters>(
          listener: (context, filters) {
            // The category chip was removed: its sub-categories go too.
            if (!filters.hasCategory) {
              context.read<CategoryDetailBloc>().add(OnClearCategoryDetail());
            }
            _rerun();
          },
        ),
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) =>
              context.read<SearchLocationCubit>().state == null &&
              current is LocationLoaded &&
              !(previous is LocationLoaded &&
                  previous.location.latitude == current.location.latitude &&
                  previous.location.longitude == current.location.longitude),
          listener: (_, _) => _rerun(),
        ),
      ],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              controller: _controller,
              hintText: AppStrings.searchHint,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              onTap: () {
                if (_choosingLocation) {
                  setState(() => _choosingLocation = false);
                }
              },
              onChanged: (value) {
                // Cleared text goes back to the panel.
                if (value.isEmpty && _hasSearched) _clear();
                if (!_hasSearched) {
                  setState(() {}); // panel switches on the text length
                  _refreshPanel();
                }
              },
              trailing: [
                IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: AppStrings.searchAction,
                  onPressed: _search,
                ),
              ],
            ),
          ),
          if (!_choosingLocation) ...[
            Row(
              children: [
                Expanded(
                  child: SearchLocationBar(onChange: _startChoosingLocation),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: SearchFilterButton(onPressed: _openFilters),
                ),
              ],
            ),
            const ActiveFilterChips(),
            const SubcategoryChips(),
          ],
          const Divider(height: 1),
          Expanded(
            child: _choosingLocation
                ? LocationPicker(
                    onDone: () => setState(() => _choosingLocation = false),
                  )
                : _hasSearched
                ? _Results(onRetry: _search)
                : SearchPanel(
                    query: _controller.text,
                    onCategory: _selectCategory,
                    onShowAll: _search,
                    onRetry: _refreshPanel,
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

/// Deals and Products as two tabs: each has its own list, scroll position and
/// pagination.
class _Results extends StatelessWidget {
  final VoidCallback onRetry;

  const _Results({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(
                child: BlocBuilder<DealsBloc, DealsState>(
                  builder: (_, state) => Text(
                    state is DealsLoaded
                        ? '${AppStrings.deals} (${state.total})'
                        : AppStrings.deals,
                  ),
                ),
              ),
              Tab(
                child: BlocBuilder<ProductsBloc, ProductsState>(
                  builder: (_, state) => Text(
                    state is ProductsLoaded
                        ? '${AppStrings.products} (${state.total})'
                        : AppStrings.products,
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _DealsList(onRetry: onRetry),
                _ProductsList(onRetry: onRetry),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DealsList extends StatelessWidget {
  final VoidCallback onRetry;

  const _DealsList({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DealsBloc, DealsState>(
      builder: (context, state) => switch (state) {
        DealsInitial() ||
        DealsLoading() => const Center(child: CircularProgressIndicator()),
        DealsError(:final message) => AppErrorView(
          message: message,
          onRetry: onRetry,
        ),
        DealsLoaded(:final items, :final filters) when items.isEmpty => Center(
          child: filters.radiusKm == null
              ? const Text(AppStrings.noDealsFound)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppStrings.noDealsWithin(filters.radiusKm!)),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () =>
                          context.read<DealsBloc>().add(OnWidenDeals()),
                      child: const Text(AppStrings.showDealsEverywhere),
                    ),
                  ],
                ),
        ),
        DealsLoaded() => PaginatedListView(
          itemCount: state.items.length,
          hasMore: state.hasMore,
          isLoadingMore: state.isLoadingMore,
          loadMoreError: state.loadMoreError,
          onLoadMore: () => context.read<DealsBloc>().add(OnLoadMoreDeals()),
          itemBuilder: (context, index) {
            final deal = state.items[index];
            return CatalogCardActions(
              ref: CatalogRef.deal(
                deal.id,
                packageId: deal.packages.isEmpty
                    ? null
                    : deal.packages.first.id,
              ),
              detailRoute: RoutesName.dealDetail(deal.slug),
              builder:
                  (
                    context, {
                    required onTap,
                    required onAddToCart,
                    required onFavorite,
                    required isFavorite,
                  }) => CatalogItemCard(
                    imageUrl: deal.imageUrl,
                    title: deal.title,
                    price: deal.salePrice,
                    originalPrice: deal.originalPrice,
                    discountPercent: deal.discountPercent,
                    vendorName: deal.vendor?.businessName,
                    locationText:
                        deal.branch?.address ??
                        deal.branch?.city ??
                        deal.vendor?.city,
                    distanceText: Formatters.distanceKm(deal.distanceKm),
                    isFavorite: isFavorite,
                    onTap: onTap,
                    onAddToCart: onAddToCart,
                    onFavorite: onFavorite,
                  ),
            );
          },
        ),
      },
    );
  }
}

class _ProductsList extends StatelessWidget {
  final VoidCallback onRetry;

  const _ProductsList({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsBloc, ProductsState>(
      builder: (context, state) => switch (state) {
        ProductsInitial() ||
        ProductsLoading() => const Center(child: CircularProgressIndicator()),
        ProductsError(:final message) => AppErrorView(
          message: message,
          onRetry: onRetry,
        ),
        ProductsLoaded(:final items) when items.isEmpty => const Center(
          child: Text(AppStrings.noProductsFound),
        ),
        ProductsLoaded() => PaginatedListView(
          itemCount: state.items.length,
          hasMore: state.hasMore,
          isLoadingMore: state.isLoadingMore,
          loadMoreError: state.loadMoreError,
          onLoadMore: () =>
              context.read<ProductsBloc>().add(OnLoadMoreProducts()),
          itemBuilder: (context, index) {
            final product = state.items[index];
            return CatalogCardActions(
              ref: CatalogRef.product(product.id),
              detailRoute: RoutesName.productDetail(product.slug),
              builder:
                  (
                    context, {
                    required onTap,
                    required onAddToCart,
                    required onFavorite,
                    required isFavorite,
                  }) => CatalogItemCard(
                    imageUrl: product.image,
                    title: product.name,
                    price: product.price,
                    originalPrice: product.originalPrice,
                    discountPercent: product.discount,
                    vendorName: product.brand ?? product.vendor?.businessName,
                    locationText: product.vendor?.city,
                    isFavorite: isFavorite,
                    onTap: onTap,
                    onAddToCart: onAddToCart,
                    onFavorite: onFavorite,
                  ),
            );
          },
        ),
      },
    );
  }
}

/// Wishlist and cart shortcuts (with item counts) for a screen's app bar, so
/// they open without going back to the home tabs.
class SavedItemsActions extends StatelessWidget {
  const SavedItemsActions({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavCountsCubit, NavCounts>(
      builder: (context, counts) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: AppStrings.navWishlist,
            icon: CountBadge(
              count: counts.wishlist,
              child: const Icon(Icons.favorite_border),
            ),
            onPressed: () => context.push(RoutesName.wishlistScreen),
          ),
          IconButton(
            tooltip: AppStrings.navCart,
            icon: CountBadge(
              count: counts.cart,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: () => context.push(RoutesName.cartScreen),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
