import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../account/screens/account_tab.dart';
import '../../cart/screens/cart_tab.dart';
import '../../categories/screens/categories_tab.dart';
import '../../wishlist/screens/wishlist_tab.dart';
import '../../../core/widgets/count_badge.dart';
import '../../../core/widgets/location_listener.dart';
import '../../../shared/bloc/nav_counts_cubit.dart';
import '../../cart/bloc/cart_cubit.dart';
import '../../wishlist/bloc/wishlist_cubit.dart';
import '../../../core/widgets/location_label.dart';
import '../../location/bloc/location_bloc.dart';
import '../../location/widgets/change_location_sheet.dart';
import '../widgets/deals_by_category_section.dart';
import '../widgets/home_hero_slider.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/home_tag_sections.dart';
import '../widgets/how_it_works_section.dart';
import '../../../shared/widgets/category_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _searchKey = GlobalKey();

  /// True once the search bar has scrolled under the top edge.
  final ValueNotifier<bool> _searchStuck = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    // Detect the location used later to filter products.
    context.read<LocationBloc>().add(OnFetchLocation());
    context.read<NavCountsCubit>().refresh();
    _scroll.addListener(_updateSearchStuck);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchStuck.dispose();
    super.dispose();
  }

  void _updateSearchStuck() {
    final box = _searchKey.currentContext?.findRenderObject();
    // Far below the fold the bar is not built at all: it is stuck if we have
    // scrolled at all.
    final stuck = box is RenderBox && box.attached
        ? box.localToGlobal(Offset.zero).dy <= MediaQuery.paddingOf(context).top
        : _scroll.offset > 0;
    _searchStuck.value = stuck;
  }

  Widget _searchBar() =>
      HomeSearchBar(onTap: () => context.push(RoutesName.searchScreen));

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  Widget _buildHomeBody(ColorScheme colorScheme, ThemeData theme) {
    final textTheme = theme.textTheme;

    final scroll = CustomScrollView(
      controller: _scroll,
      slivers: [
        // App bar
        SliverAppBar(
          centerTitle: false,
          backgroundColor: colorScheme.surfaceContainerLowest,
          scrolledUnderElevation: 1,
          surfaceTintColor: colorScheme.primary,
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            tooltip: 'Browse categories',
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting,
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text('Welcome back', style: textTheme.titleMedium),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Semantics(
                button: true,
                label: AppStrings.navAccount,
                child: InkResponse(
                  radius: 24,
                  onTap: () => context.push(RoutesName.accountScreen),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.person_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverToBoxAdapter(
            child: LocationLabel(
              onTap: () => showChangeLocationSheet(context),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          sliver: SliverToBoxAdapter(
            child: KeyedSubtree(key: _searchKey, child: _searchBar()),
          ),
        ),

        const SliverToBoxAdapter(child: HomeHeroHeading()),
        const SliverToBoxAdapter(child: HomeHero()),

        // Deals by category — dynamic, from the categories API
        SliverToBoxAdapter(
          child: DealsByCategorySection(
            onSeeAll: () => setState(() => _navIndex = 1),
          ),
        ),

        // Tagged deal sections (New, Hot Deal, Deal, Expire Soon) — from the API
        const SliverToBoxAdapter(child: HomeTagSections()),

        const SliverToBoxAdapter(child: HowItWorksSection()),

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );

    return Stack(
      children: [
        scroll,
        ValueListenableBuilder<bool>(
          valueListenable: _searchStuck,
          builder: (context, stuck, _) => stuck
              ? Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Material(
                    color: colorScheme.surfaceContainerLowest,
                    elevation: 1,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        MediaQuery.paddingOf(context).top + 8,
                        16,
                        8,
                      ),
                      child: _searchBar(),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildNavigationBar(NavCounts counts) {
    return NavigationBar(
      selectedIndex: _navIndex,
      onDestinationSelected: (i) {
        setState(() => _navIndex = i);
        context.read<NavCountsCubit>().refresh();
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: AppStrings.navHome,
        ),
        const NavigationDestination(
          icon: Icon(Icons.category_outlined),
          selectedIcon: Icon(Icons.category),
          label: AppStrings.navCategories,
        ),
        NavigationDestination(
          icon: CountBadge(
            count: counts.wishlist,
            child: const Icon(Icons.favorite_border),
          ),
          selectedIcon: CountBadge(
            count: counts.wishlist,
            child: const Icon(Icons.favorite),
          ),
          label: AppStrings.navWishlist,
        ),
        NavigationDestination(
          icon: CountBadge(
            count: counts.cart,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          selectedIcon: CountBadge(
            count: counts.cart,
            child: const Icon(Icons.shopping_cart),
          ),
          label: AppStrings.navCart,
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: AppStrings.navAccount,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colorScheme.surfaceContainerLowest,
      drawer: const CategoryDrawer(),
      bottomNavigationBar: MultiBlocListener(
        listeners: [
          // Added to the cart / wishlist from anywhere: refresh the badges.
          BlocListener<CartCubit, CartState>(
            listener: (context, _) => context.read<NavCountsCubit>().refresh(),
          ),
          BlocListener<WishlistCubit, WishlistState>(
            listener: (context, _) => context.read<NavCountsCubit>().refresh(),
          ),
        ],
        child: BlocBuilder<NavCountsCubit, NavCounts>(
          builder: (context, counts) => _buildNavigationBar(counts),
        ),
      ),
      // Wishlist / cart rebuild on each visit so they always show fresh data.
      body: LocationListener(
        child: switch (_navIndex) {
          0 => _buildHomeBody(colorScheme, theme),
          1 => const CategoriesTab(),
          2 => const WishlistTab(),
          3 => CartTab(onContinueBrowsing: () => setState(() => _navIndex = 0)),
          _ => const AccountTab(),
        },
      ),
    );
  }
}
