import 'package:dio/dio.dart';

import '../constants/app_configs.dart';
import '../constants/endpoints.dart';
import '../constants/storage_keys.dart';
import 'local_storage.dart';

/// Gets a new access token from the stored refresh token.
///
/// The API keeps the refresh token in an HttpOnly cookie
/// (`msd_refresh_token`) and protects `/auth/refresh` with a double-submit
/// CSRF token (`msd_csrf_token` cookie + `X-CSRF-Token` header). A mobile app
/// has no cookie jar, so the refresh token is stored on the device and both
/// cookies are sent by hand.
class TokenRefresher {
  TokenRefresher._();

  static const refreshCookie = 'msd_refresh_token';
  static const csrfCookie = 'msd_csrf_token';

  /// Several requests can fail at once; they all share one refresh call
  /// (a rotating refresh token would be rejected the second time).
  static Future<String?>? _inFlight;

  /// Returns the new access token, or null when it could not be refreshed.
  /// The stored session is cleared only when the server rejects the refresh
  /// token; a network error keeps it so the next attempt can succeed.
  static Future<String?> refresh({LocalStorage? storage, Dio? dio}) {
    return _inFlight ??= _run(
      storage ?? LocalStorage(),
      dio,
    ).whenComplete(() => _inFlight = null);
  }

  /// Reads the value of cookie [name] from `Set-Cookie` header lines.
  static String? cookieValue(List<String>? setCookies, String name) {
    for (final line in setCookies ?? const <String>[]) {
      final pair = line.split(';').first.trim();
      if (pair.startsWith('$name=')) {
        final value = pair.substring(name.length + 1);
        return value.isEmpty ? null : value;
      }
    }
    return null;
  }

  static Future<String?> _run(LocalStorage storage, Dio? dio) async {
    final refreshToken = await storage.getString(StorageKeys.refreshToken);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    // A plain client: the app client's interceptor would call back into here.
    final client =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: AppConfigs.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            responseType: ResponseType.json,
          ),
        );

    try {
      final csrfRes = await client.get(Endpoints.csrf);
      final csrf = (csrfRes.data?['data']?['csrfToken']) as String?;
      if (csrf == null || csrf.isEmpty) return null;

      final res = await client.post(
        Endpoints.refresh,
        options: Options(
          headers: {
            'X-CSRF-Token': csrf,
            'Cookie': '$refreshCookie=$refreshToken; $csrfCookie=$csrf',
          },
        ),
      );

      final accessToken = (res.data?['data']?['accessToken']) as String?;
      if (accessToken == null || accessToken.isEmpty) return null;
      await storage.saveString(StorageKeys.accessToken, accessToken);

      // The server may rotate the refresh token.
      final rotated = cookieValue(res.headers['set-cookie'], refreshCookie);
      if (rotated != null) {
        await storage.saveString(StorageKeys.refreshToken, rotated);
      }
      return accessToken;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        await storage.remove(StorageKeys.accessToken);
        await storage.remove(StorageKeys.refreshToken);
        await storage.remove(StorageKeys.roles);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
