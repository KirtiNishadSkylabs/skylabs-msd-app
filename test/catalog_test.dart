import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:msd/core/error/failure.dart';
import 'package:msd/features/categories/bloc/categories_bloc.dart';
import 'package:msd/features/categories/model/category_model.dart';
import 'package:msd/features/categories/model/repositories/categories_repository.dart';
import 'package:msd/features/categories/model/repositories/categories_repository_impl.dart';
import 'package:msd/features/deals/bloc/deals_bloc.dart';
import 'package:msd/features/deals/model/deal_model.dart';
import 'package:msd/features/deals/model/repositories/deals_repository.dart';
import 'package:msd/features/deals/model/repositories/deals_repository_impl.dart';
import 'package:msd/features/products/bloc/products_bloc.dart';
import 'package:msd/features/products/model/product_model.dart';
import 'package:msd/features/products/model/repositories/products_repository.dart';
import 'package:msd/features/products/model/repositories/products_repository_impl.dart';
import 'package:msd/shared/models/paged_result.dart';
import 'package:msd/shared/models/search_filters.dart';

// Trimmed copies of real API responses.
const _categoriesJson = {
  'data': [
    {
      'id': 'c1',
      'name': 'Hair',
      'slug': 'hair',
      'type': 'SERVICE',
      'children': [
        {
          'id': 'c1a',
          'name': 'Haircut & Styling',
          'slug': 'hair-cut',
          'children': [],
        },
      ],
    },
  ],
  'error': null,
};

const _dealsJson = {
  'data': [
    {
      'id': 'd1',
      'title': 'Wellness Retreat Experience',
      'slug': 'wellness-retreat',
      'originalPrice': '3000',
      'salePrice': '2500',
      'discountPercent': 16,
      'durationMinutes': 30,
      'images': ['https://example.com/a.jpg'],
      'category': {'id': 'c', 'name': 'Spa & Wellness', 'slug': 'spa'},
      'vendor': {
        'id': 'v',
        'slug': 'u',
        'businessName': 'UrbanGlow',
        'city': 'New Delhi',
      },
      'branch': {
        'id': 'b',
        'name': 'CP',
        'latitude': '28.6315',
        'longitude': '77.2167',
      },
      'packages': [
        {
          'id': 'p',
          'durationMinutes': 30,
          'sellingPrice': '2500',
          'originalPrice': '3000',
        },
      ],
      'distanceKm': 5.85,
      'tag': null,
    },
  ],
  'error': null,
  'meta': {'total': 38, 'page': 1, 'pageSize': 12},
};

const _productsJson = {
  'data': [
    {
      'id': 'p1',
      'name': 'Daily Hair Care Shampoo',
      'slug': 'shampoo',
      'brand': 'VitalityCare',
      'image': 'https://example.com/p.jpg',
      'price': '699',
      'originalPrice': '899',
      'discount': 22,
      'vendor': {'id': 'v', 'slug': 'vit', 'businessName': 'Vitality'},
    },
  ],
  'error': null,
  'meta': {'total': 32, 'page': 1, 'pageSize': 12},
};

class _Adapter implements HttpClientAdapter {
  final Map<String, Map<String, dynamic>> byPath;
  final List<RequestOptions> requests = [];

  _Adapter(this.byPath);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = byPath[options.path];
    return ResponseBody.fromString(
      jsonEncode(body ?? {'data': null, 'error': 'nope'}),
      body == null ? 500 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeCategories implements CategoriesRepository {
  final bool ok;
  _FakeCategories({this.ok = true});

  @override
  Future<Either<Failure, CategoryModel>> getCategory(String slug) async => ok
      ? Right(
          CategoryModel.fromJson(
            _categoriesJson['data']![0] as Map<String, dynamic>,
          ),
        )
      : const Left(ServerFailure('x'));

  @override
  Future<Either<Failure, List<CategoryModel>>> getCategories() async => ok
      ? Right([
          CategoryModel.fromJson(
            _categoriesJson['data']![0] as Map<String, dynamic>,
          ),
        ])
      : const Left(NetworkFailure('offline'));
}

/// Builds page [page] of [total] fake items.
PagedResult<T> _page<T>(
  int page,
  int pageSize,
  int total,
  T Function(int index) build,
) {
  final start = (page - 1) * pageSize;
  final count = (total - start).clamp(0, pageSize);
  return PagedResult(
    items: [for (var i = 0; i < count; i++) build(start + i)],
    total: total,
    page: page,
    pageSize: pageSize,
  );
}

class _FakeDeals implements DealsRepository {
  @override
  Future<Either<Failure, DealModel>> getDeal(String slug) async =>
      Right(DealModel(id: "d", title: "Deal", slug: slug));

  final bool ok;
  final int total;

  /// Pages that fail (to test "load more" errors).
  final Set<int> failPages = {};
  Duration delay = Duration.zero;
  final List<int> requestedPages = [];
  String? lastQuery;
  double? lastLat;

  _FakeDeals({this.ok = true, this.total = 38});

  @override
  Future<Either<Failure, PagedResult<DealModel>>> getDeals({
    String query = '',
    int page = 1,
    int pageSize = 12,
    double? latitude,
    double? longitude,
    SearchFilters filters = const SearchFilters(),
  }) async {
    requestedPages.add(page);
    lastQuery = query;
    lastLat = latitude;
    await Future<void>.delayed(delay);
    if (!ok || failPages.contains(page)) {
      return const Left(ServerFailure('deals down'));
    }
    return Right(
      _page(
        page,
        pageSize,
        total,
        (i) => DealModel(id: 'd$i', title: '$query Deal $i', slug: 's$i'),
      ),
    );
  }
}

class _FakeProducts implements ProductsRepository {
  @override
  Future<Either<Failure, ProductModel>> getProduct(String slug) async =>
      Right(ProductModel(id: "p", name: "Product", slug: slug));

  final bool ok;
  final int total;
  final List<int> requestedPages = [];

  _FakeProducts({this.ok = true, this.total = 32});

  @override
  Future<Either<Failure, PagedResult<ProductModel>>> getProducts({
    String query = '',
    int page = 1,
    int pageSize = 12,
    SearchFilters filters = const SearchFilters(),
  }) async {
    requestedPages.add(page);
    if (!ok) return const Left(ServerFailure('products down'));
    return Right(
      _page(
        page,
        pageSize,
        total,
        (i) => ProductModel(id: 'p$i', name: 'Product $i', slug: 's$i'),
      ),
    );
  }
}

Future<List<S>> _collect<S>(Bloc<dynamic, S> bloc, dynamic event) async {
  final states = <S>[];
  final sub = bloc.stream.listen(states.add);
  bloc.add(event);
  await Future<void>.delayed(const Duration(milliseconds: 50));
  await sub.cancel();
  await bloc.close();
  return states;
}

void main() {
  group('models', () {
    test('deal parses string prices, branch coords and distance', () {
      final deal = DealModel.fromJson(
        (_dealsJson['data'] as List).first as Map<String, dynamic>,
      );
      expect(deal.salePrice, 2500);
      expect(deal.discountPercent, 16);
      expect(deal.branch?.latitude, 28.6315);
      expect(deal.packages.single.sellingPrice, 2500);
      expect(deal.distanceKm, 5.85);
      expect(deal.imageUrl, 'https://example.com/a.jpg');
      expect(deal.vendor?.businessName, 'UrbanGlow');
    });

    test('product and pagination meta', () {
      final page = PagedResult.fromBody(_productsJson, ProductModel.fromJson);
      expect(page.items.single.price, 699);
      expect(page.total, 32);
      expect(page.hasMore, isTrue);
    });
  });

  group('repositories', () {
    late _Adapter adapter;
    late Dio dio;

    setUp(() {
      adapter = _Adapter({
        '/api/v1/catalog/categories': _categoriesJson,
        '/api/v1/catalog/deals': _dealsJson,
        '/api/v1/catalog/products': _productsJson,
      });
      dio = Dio()..httpClientAdapter = adapter;
    });

    test('categories', () async {
      final r = (await CategoriesRepositoryImpl(
        dio: dio,
      ).getCategories()).getOrElse((_) => throw 'Left');
      expect(r.single.children.single.name, 'Haircut & Styling');
    });

    test('category by slug: GET /catalog/categories/{slug}', () async {
      adapter.byPath['/api/v1/catalog/categories/hair'] = {
        'data': (_categoriesJson['data']![0] as Map<String, dynamic>),
        'error': null,
      };
      final c = (await CategoriesRepositoryImpl(
        dio: dio,
      ).getCategory('hair')).getOrElse((_) => throw 'Left');
      expect(adapter.requests.single.path, '/api/v1/catalog/categories/hair');
      expect(c.children.single.name, 'Haircut & Styling');
    });

    test('deals: no search param when query empty; location is sent', () async {
      await DealsRepositoryImpl(
        dio: dio,
      ).getDeals(latitude: 28.59, longitude: 77.16);
      final q = adapter.requests.single.queryParameters;
      expect(q.containsKey('search'), isFalse);
      expect(q['latitude'], 28.59);
      expect(q['pageSize'], 12);
    });

    test('products: text query is sent as `search`', () async {
      await ProductsRepositoryImpl(dio: dio).getProducts(query: '  shampoo ');
      final q = adapter.requests.single.queryParameters;
      expect(q['search'], 'shampoo');
      expect(q.containsKey('latitude'), isFalse);
    });

    test(
      'deals: filters become query params (radius needs a location)',
      () async {
        await DealsRepositoryImpl(dio: dio).getDeals(
          latitude: 12.9784,
          longitude: 77.6408,
          filters: const SearchFilters(radiusKm: 20, minPrice: 1500),
        );
        final q = adapter.requests.single.queryParameters;
        expect(q['radiusKm'], 20);
        expect(q['minPrice'], 1500); // whole numbers, not 1500.0
        expect(q.containsKey('maxPrice'), isFalse);
      },
    );

    test('deals: radius is dropped without a location', () async {
      await DealsRepositoryImpl(
        dio: dio,
      ).getDeals(filters: const SearchFilters(radiusKm: 20, maxPrice: 2500));
      final q = adapter.requests.single.queryParameters;
      expect(q.containsKey('radiusKm'), isFalse);
      expect(q['maxPrice'], 2500);
    });

    test('products: only the price range is sent, never the radius', () async {
      await ProductsRepositoryImpl(dio: dio).getProducts(
        filters: const SearchFilters(
          radiusKm: 20,
          minPrice: 100,
          maxPrice: 900,
        ),
      );
      final q = adapter.requests.single.queryParameters;
      expect(q['minPrice'], 100);
      expect(q['maxPrice'], 900);
      expect(q.containsKey('radiusKm'), isFalse);
    });

    test('HTTP error becomes a Failure', () async {
      final bad = Dio()..httpClientAdapter = _Adapter({});
      expect(
        (await CategoriesRepositoryImpl(dio: bad).getCategories()).isLeft(),
        isTrue,
      );
      expect((await DealsRepositoryImpl(dio: bad).getDeals()).isLeft(), isTrue);
      expect(
        (await ProductsRepositoryImpl(dio: bad).getProducts()).isLeft(),
        isTrue,
      );
    });
  });

  group('CategoriesBloc', () {
    test('loads', () async {
      final s = await _collect(
        CategoriesBloc(categoriesRepository: _FakeCategories()),
        OnLoadCategories(),
      );
      expect(s.first, isA<CategoriesLoading>());
      expect(s.last, isA<CategoriesLoaded>());
    });

    test('error', () async {
      final s = await _collect(
        CategoriesBloc(categoriesRepository: _FakeCategories(ok: false)),
        OnLoadCategories(),
      );
      expect((s.last as CategoriesError).message, 'offline');
    });
  });

  group('DealsBloc', () {
    test(
      'empty query loads page 1 of all deals, location passed through',
      () async {
        final repo = _FakeDeals(total: 30);
        final s = await _collect(
          DealsBloc(dealsRepository: repo),
          OnFetchDeals(latitude: 28.5, longitude: 77.1),
        );
        final loaded = s.last as DealsLoaded;
        expect(loaded.items.length, 12);
        expect(loaded.total, 30);
        expect(loaded.page, 1);
        expect(loaded.hasMore, isTrue);
        expect(repo.lastQuery, '');
        expect(repo.lastLat, 28.5);
      },
    );

    test('error and reset', () async {
      final bloc = DealsBloc(dealsRepository: _FakeDeals(ok: false));
      final s = await _collect(bloc, OnFetchDeals());
      expect((s.last as DealsError).message, 'deals down');

      final reset = DealsBloc(dealsRepository: _FakeDeals());
      final r = await _collect(reset, OnResetDeals());
      expect(r.single, isA<DealsInitial>());
    });

    test('load more appends pages until everything is loaded', () async {
      final repo = _FakeDeals(total: 30); // pages of 12, 12, 6
      final bloc = DealsBloc(dealsRepository: repo);
      bloc.add(OnFetchDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(OnLoadMoreDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var s = bloc.state as DealsLoaded;
      expect(s.items.length, 24);
      expect(s.page, 2);
      expect(s.hasMore, isTrue);

      bloc.add(OnLoadMoreDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      s = bloc.state as DealsLoaded;
      expect(s.items.length, 30);
      expect(s.hasMore, isFalse);
      expect(s.items.map((d) => d.id).toSet().length, 30); // no duplicates

      bloc.add(OnLoadMoreDeals()); // nothing left: no request
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repo.requestedPages, [1, 2, 3]);
      await bloc.close();
    });

    test('repeated load-more triggers fetch the page only once', () async {
      final repo = _FakeDeals(total: 30);
      final bloc = DealsBloc(dealsRepository: repo);
      bloc.add(OnFetchDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      repo.delay = const Duration(milliseconds: 50);
      bloc
        ..add(OnLoadMoreDeals())
        ..add(OnLoadMoreDeals())
        ..add(OnLoadMoreDeals());
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(repo.requestedPages, [1, 2]);
      expect((bloc.state as DealsLoaded).items.length, 24);
      await bloc.close();
    });

    test('a failed page keeps the list; retry loads it', () async {
      final repo = _FakeDeals(total: 30)..failPages.add(2);
      final bloc = DealsBloc(dealsRepository: repo);
      bloc.add(OnFetchDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(OnLoadMoreDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var s = bloc.state as DealsLoaded;
      expect(s.items.length, 12);
      expect(s.isLoadingMore, isFalse);
      expect(s.loadMoreError, 'deals down');

      repo.failPages.clear();
      bloc.add(OnLoadMoreDeals());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      s = bloc.state as DealsLoaded;
      expect(s.items.length, 24);
      expect(s.loadMoreError, isNull);
      await bloc.close();
    });

    test(
      'a slow page for an old search is not appended to a new search',
      () async {
        final repo = _FakeDeals(total: 30);
        final bloc = DealsBloc(dealsRepository: repo);
        bloc.add(OnFetchDeals(query: 'old'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        repo.delay = const Duration(milliseconds: 60);
        bloc.add(OnLoadMoreDeals()); // slow, for "old"
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(OnFetchDeals(query: 'new')); // replaces the list
        await Future<void>.delayed(const Duration(milliseconds: 200));

        final s = bloc.state as DealsLoaded;
        expect(s.query, 'new');
        expect(s.items.length, 12); // page 1 of "new" only
        expect(s.items.every((d) => d.title.startsWith('new')), isTrue);
        expect(s.isLoadingMore, isFalse);
        await bloc.close();
      },
    );
  });

  group('ProductsBloc', () {
    test('loads page 1, then load more appends', () async {
      final repo = _FakeProducts(total: 32);
      final bloc = ProductsBloc(productsRepository: repo);
      bloc.add(OnFetchProducts());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var s = bloc.state as ProductsLoaded;
      expect(s.items.length, 12);
      expect(s.total, 32);

      bloc.add(OnLoadMoreProducts());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      s = bloc.state as ProductsLoaded;
      expect(s.items.length, 24);
      expect(s.hasMore, isTrue);
      expect(repo.requestedPages, [1, 2]);
      await bloc.close();
    });

    test('error', () async {
      final s = await _collect(
        ProductsBloc(productsRepository: _FakeProducts(ok: false)),
        OnFetchProducts(),
      );
      expect((s.last as ProductsError).message, 'products down');
    });
  });

  test('deals and products blocs are independent', () async {
    final deals = DealsBloc(dealsRepository: _FakeDeals(ok: false));
    final products = ProductsBloc(productsRepository: _FakeProducts());
    deals.add(OnFetchDeals());
    products.add(OnFetchProducts());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(deals.state, isA<DealsError>());
    expect(products.state, isA<ProductsLoaded>());
    await deals.close();
    await products.close();
  });
}
