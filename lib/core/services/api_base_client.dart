import 'package:dio/dio.dart';
import 'package:msd/core/constants/app_configs.dart';
import 'package:msd/core/constants/storage_keys.dart';

import 'package:msd/core/constants/endpoints.dart';

import 'local_storage.dart';
import 'session_service.dart';
import 'token_refresher.dart';

class ApiBaseClient {
  ApiBaseClient._();

  static final ApiBaseClient _instance = ApiBaseClient._();

  factory ApiBaseClient() => _instance;

  late final Dio _dio = _client();

  Dio get client => _dio;

  Dio _client() {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: AppConfigs.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {"content-type": "application/json"},
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Every request carries the access token once the user is signed
          // in (cart and wishlist need it). A header a caller set itself wins.
          if (!options.headers.containsKey('Authorization')) {
            final token = await _validToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (error, handler) async {
          // The server rejected the access token (e.g. revoked): refresh it
          // once and replay the request.
          final req = error.requestOptions;
          final canRetry =
              error.response?.statusCode == 401 &&
              req.extra['retried'] != true &&
              !req.path.startsWith(Endpoints.auth);
          if (canRetry) {
            final token = await TokenRefresher.refresh();
            if (token != null) {
              req.extra['retried'] = true;
              req.headers['Authorization'] = 'Bearer $token';
              try {
                return handler.resolve(await dio.fetch(req));
              } on DioException catch (e) {
                return handler.next(e);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  /// The stored access token, or null when signed out / expired (an expired
  /// token is cleared, so public endpoints never get a stale one).
  static Future<String?> _validToken() async {
    try {
      final storage = LocalStorage();
      if (!await SessionService(storage: storage).isLoggedIn()) return null;
      return await storage.getString(StorageKeys.accessToken);
    } catch (_) {
      return null;
    }
  }
}
