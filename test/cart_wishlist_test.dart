import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:msd/core/constants/storage_keys.dart';
import 'package:msd/core/error/failure.dart';
import 'package:msd/core/services/api_base_client.dart';
import 'package:msd/features/cart/bloc/cart_cubit.dart';
import 'package:msd/features/cart/model/repositories/cart_repository.dart';
import 'package:msd/features/cart/model/repositories/cart_repository_impl.dart';
import 'package:msd/features/deals/model/deal_model.dart';
import 'package:msd/features/detail/model/detail_view.dart';
import 'package:msd/features/wishlist/bloc/wishlist_cubit.dart';
import 'package:msd/features/wishlist/model/repositories/wishlist_repository.dart';
import 'package:msd/features/wishlist/model/repositories/wishlist_repository_impl.dart';
import 'package:msd/shared/models/catalog_ref.dart';
import 'package:msd/shared/models/saved_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records requests and answers `{data: {}, error: null}` (or a canned body).
class _Adapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  Object? body = {'data': {}, 'error': null};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Cart implements CartRepository {
  @override
  Future<Either<Failure, Unit>> updateQuantity(
    String itemId,
    int quantity,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> removeItem(String itemId) async =>
      const Right(unit);

  final List<CatalogRef> added = [];
  bool ok = true;

  @override
  Future<Either<Failure, List<SavedItem>>> getItems() async => const Right([]);

  @override
  Future<Either<Failure, Unit>> addItem(
    CatalogRef ref, {
    int quantity = 1,
  }) async {
    added.add(ref);
    return ok ? const Right(unit) : const Left(ServerFailure('sold out'));
  }
}

class _Wishlist implements WishlistRepository {
  final List<String> calls = [];
  bool saved = false;

  @override
  Future<Either<Failure, List<SavedItem>>> getItems() async => const Right([]);

  @override
  Future<Either<Failure, Unit>> add(CatalogRef ref) async {
    calls.add('add ${ref.key}');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> remove(CatalogRef ref) async {
    calls.add('remove ${ref.key}');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, bool>> isWishlisted(CatalogRef ref) async =>
      Right(saved);
}

/// An unexpired JWT (exp far in the future).
String _jwt() {
  String part(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part({'exp': 4102444800})}.sig';
}

void main() {
  _detailTests();
  const deal = CatalogRef.deal('d1', packageId: 'pk1');
  const product = CatalogRef.product('p1');

  group('CatalogRef', () {
    test('cart and wishlist bodies', () {
      expect(deal.cartBody(2), {
        'dealId': 'd1',
        'dealPackageId': 'pk1',
        'quantity': 2,
      });
      expect(product.cartBody(1), {'productId': 'p1', 'quantity': 1});
      expect(deal.wishlistBody, {'dealId': 'd1'});
      expect(product.wishlistBody, {'productId': 'p1'});
    });

    test('key ignores the package', () {
      expect(deal.key, const CatalogRef.deal('d1').key);
    });
  });

  group('access token', () {
    late _Adapter adapter;

    setUp(() {
      adapter = _Adapter();
      ApiBaseClient().client.httpClientAdapter = adapter;
    });

    test('is sent on requests once signed in', () async {
      final token = _jwt();
      SharedPreferences.setMockInitialValues({StorageKeys.accessToken: token});

      await ApiBaseClient().client.get('/api/v1/cart');

      expect(adapter.requests.single.headers['Authorization'], 'Bearer $token');
    });

    test('is not sent when signed out', () async {
      SharedPreferences.setMockInitialValues({});

      await ApiBaseClient().client.get('/api/v1/catalog/deals');

      expect(adapter.requests.single.headers['Authorization'], isNull);
    });

    test('an expired token is not sent', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.accessToken: 'a.b.c',
      });

      await ApiBaseClient().client.get('/api/v1/catalog/deals');

      expect(adapter.requests.single.headers['Authorization'], isNull);
    });
  });

  group('repositories', () {
    late _Adapter adapter;
    late Dio dio;

    setUp(() {
      adapter = _Adapter();
      dio = Dio(BaseOptions(baseUrl: 'https://x.test'))
        ..httpClientAdapter = adapter;
    });

    test('add to cart hits GET /cart then POST /cart/items', () async {
      final result = await CartRepositoryImpl(dio: dio).addItem(deal);

      expect(result.isRight(), isTrue);
      expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'GET /api/v1/cart',
        'POST /api/v1/cart/items',
      ]);
      expect(adapter.requests.last.data, deal.cartBody(1));
    });

    test('wishlist add / remove / check use the right endpoints', () async {
      final repo = WishlistRepositoryImpl(dio: dio);
      adapter.body = {
        'data': {'wishlisted': true},
        'error': null,
      };

      await repo.add(deal);
      await repo.remove(deal);
      await repo.remove(product);
      final dealCheck = await repo.isWishlisted(deal);
      await repo.isWishlisted(product);

      expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'POST /api/v1/wishlist',
        'DELETE /api/v1/wishlist/d1',
        'DELETE /api/v1/wishlist/product/p1',
        'GET /api/v1/wishlist/check/d1',
        'GET /api/v1/wishlist/check/product/p1',
      ]);
      expect(adapter.requests.first.data, {'dealId': 'd1'});
      expect(dealCheck, const Right<Failure, bool>(true));
    });
  });

  group('CartCubit', () {
    test('signed out: asks to sign in, calls nothing', () async {
      final repo = _Cart();
      final cubit = CartCubit(
        cartRepository: repo,
        isLoggedIn: () async => false,
      );

      final outcome = await cubit.add(deal);

      expect(outcome.needsLogin, isTrue);
      expect(repo.added, isEmpty);
    });

    test('signed in: adds and reports success', () async {
      final repo = _Cart();
      final cubit = CartCubit(
        cartRepository: repo,
        isLoggedIn: () async => true,
      );

      final outcome = await cubit.add(deal);

      expect(outcome.success, isTrue);
      expect(repo.added, [deal]);
      expect(cubit.state.adding, isEmpty);
    });

    test('failure message is passed on', () async {
      final repo = _Cart()..ok = false;
      final cubit = CartCubit(
        cartRepository: repo,
        isLoggedIn: () async => true,
      );

      final outcome = await cubit.add(product);

      expect(outcome.success, isFalse);
      expect(outcome.message, 'sold out');
    });
  });

  group('WishlistCubit', () {
    test('toggle adds then removes', () async {
      final repo = _Wishlist();
      final cubit = WishlistCubit(
        wishlistRepository: repo,
        isLoggedIn: () async => true,
      );

      await cubit.toggle(product);
      expect(cubit.state.isSaved(product), isTrue);
      await cubit.toggle(product);
      expect(cubit.state.isSaved(product), isFalse);
      expect(repo.calls, ['add product:p1', 'remove product:p1']);
    });

    test('load marks an item already saved', () async {
      final repo = _Wishlist()..saved = true;
      final cubit = WishlistCubit(
        wishlistRepository: repo,
        isLoggedIn: () async => true,
      );

      await cubit.load(deal);

      expect(cubit.state.isSaved(deal), isTrue);
    });

    test('signed out: asks to sign in', () async {
      final repo = _Wishlist();
      final cubit = WishlistCubit(
        wishlistRepository: repo,
        isLoggedIn: () async => false,
      );

      final outcome = await cubit.toggle(deal);

      expect(outcome.needsLogin, isTrue);
      expect(repo.calls, isEmpty);
    });
  });

  test('DetailView from a deal uses its packages', () {
    final view = DetailView.fromDeal(
      DealModel.fromJson({
        'id': 'd1',
        'title': 'Nail Art',
        'slug': 'nail-art',
        'description': '<p>Hello</p>',
        'salePrice': '1100',
        'originalPrice': '1400',
        'packages': [
          {'id': 'pk1', 'durationMinutes': 30, 'sellingPrice': '1100'},
        ],
      }),
    );

    expect(view.sections.first.body, 'Hello');
    expect(view.options.single.label, '30 min');
    expect(view.ref(optionId: 'pk1').packageId, 'pk1');
  });
}

void _detailTests() {
  test('opening hours: 12-hour text, Closed for a closed day', () {
    final view = DetailView.fromDeal(
      DealModel.fromJson({
        'id': 'd1',
        'title': 'T',
        'slug': 't',
        'branch': {
          'id': 'b',
          'name': 'Saket Branch',
          'address': 'Saket, New Delhi',
          'openingHours': {
            'mon': {'open': true, 'start': '09:00', 'end': '20:00'},
            'sun': {'open': false},
          },
        },
      }),
    );

    expect(view.location!.name, 'Saket Branch — Saket, New Delhi');
    expect(view.location!.hours.first, (
      day: 'Monday',
      text: '09:00 AM – 08:00 PM',
    ));
    expect(view.location!.hours.last, (day: 'Sunday', text: 'Closed'));
  });
}
