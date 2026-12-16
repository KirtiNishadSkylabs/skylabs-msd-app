import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msd/core/routing/router.dart';
import 'package:msd/features/auth/bloc/auth_bloc.dart';
import 'features/auth/model/repositories/auth_repository_impl.dart';
import 'features/location/bloc/location_bloc.dart';
import 'features/location/model/repositories/location_repository.dart';
import 'features/location/model/repositories/location_repository_impl.dart';
import 'features/categories/bloc/categories_bloc.dart';
import 'features/deals/bloc/deals_bloc.dart';
import 'features/home/bloc/home_hero_bloc.dart';
import 'features/home/bloc/home_sections_bloc.dart';
import 'features/home/model/repositories/home_repository.dart';
import 'features/home/model/repositories/home_repository_impl.dart';
import 'features/products/bloc/products_bloc.dart';
import 'features/categories/model/repositories/categories_repository.dart';
import 'features/categories/model/repositories/categories_repository_impl.dart';
import 'features/deals/model/repositories/deals_repository.dart';
import 'features/deals/model/repositories/deals_repository_impl.dart';
import 'features/products/model/repositories/products_repository.dart';
import 'features/products/model/repositories/products_repository_impl.dart';
import 'features/cart/bloc/cart_cubit.dart';
import 'features/checkout/model/repositories/checkout_repository.dart';
import 'features/checkout/model/repositories/checkout_repository_impl.dart';
import 'features/cart/model/repositories/cart_repository.dart';
import 'features/cart/model/repositories/cart_repository_impl.dart';
import 'features/wishlist/bloc/wishlist_cubit.dart';
import 'features/wishlist/model/repositories/wishlist_repository.dart';
import 'features/wishlist/model/repositories/wishlist_repository_impl.dart';
import 'features/account/model/repositories/account_repository.dart';
import 'features/account/model/repositories/account_repository_impl.dart';
import 'features/info/model/repositories/info_repository.dart';
import 'features/info/model/repositories/info_repository_impl.dart';
import 'shared/bloc/nav_counts_cubit.dart';
import 'theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  MaterialTheme? _materialTheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _materialTheme = MaterialTheme(Theme.of(context).textTheme);
  }

  @override
  Widget build(BuildContext context) {
    final theme = _materialTheme ?? MaterialTheme(Theme.of(context).textTheme);
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LocationRepository>(
          create: (_) => LocationRepositoryImpl(),
        ),
        RepositoryProvider<CategoriesRepository>(
          create: (_) => CategoriesRepositoryImpl(),
        ),
        RepositoryProvider<DealsRepository>(
          create: (_) => DealsRepositoryImpl(),
        ),
        RepositoryProvider<HomeRepository>(create: (_) => HomeRepositoryImpl()),
        RepositoryProvider<ProductsRepository>(
          create: (_) => ProductsRepositoryImpl(),
        ),
        RepositoryProvider<InfoRepository>(create: (_) => InfoRepositoryImpl()),
        RepositoryProvider<AccountRepository>(
          create: (_) => AccountRepositoryImpl(),
        ),
        RepositoryProvider<CartRepository>(create: (_) => CartRepositoryImpl()),
        RepositoryProvider<CheckoutRepository>(
          create: (_) => CheckoutRepositoryImpl(),
        ),
        RepositoryProvider<WishlistRepository>(
          create: (_) => WishlistRepositoryImpl(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(authRepository: AuthRepositoryImpl()),
          ),
          BlocProvider(
            create: (context) => LocationBloc(
              locationRepository: context.read<LocationRepository>(),
            ),
          ),
          // Created lazily on first use, so categories load the first time any
          // screen needs them and are then reused app-wide.
          BlocProvider(
            create: (context) => CategoriesBloc(
              categoriesRepository: context.read<CategoriesRepository>(),
            )..add(OnLoadCategories()),
          ),
          BlocProvider(
            create: (context) =>
                DealsBloc(dealsRepository: context.read<DealsRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                HomeHeroBloc(homeRepository: context.read<HomeRepository>()),
          ),
          BlocProvider(
            create: (context) => HomeSectionsBloc(
              homeRepository: context.read<HomeRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                CartCubit(cartRepository: context.read<CartRepository>()),
          ),
          BlocProvider(
            create: (context) => NavCountsCubit(
              cartRepository: context.read<CartRepository>(),
              wishlistRepository: context.read<WishlistRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => WishlistCubit(
              wishlistRepository: context.read<WishlistRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ProductsBloc(
              productsRepository: context.read<ProductsRepository>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'MSD - MySpaDeal',
          theme: theme.light(),
          darkTheme: theme.dark(),
          themeMode: ThemeMode.system,
          routerConfig: AppRoutes.routes,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
