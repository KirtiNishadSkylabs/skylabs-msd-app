import 'dart:convert';

import '../constants/storage_keys.dart';
import '../routing/routes_name.dart';
import 'local_storage.dart';

/// Decides where the app starts, based on what is stored on the device.
class SessionService {
  final LocalStorage _storage;

  SessionService({LocalStorage? storage})
    : _storage = storage ?? LocalStorage();

  /// Logged in = a stored access token that has not expired yet.
  /// An expired token is removed (the API has no refresh endpoint yet).
  Future<bool> isLoggedIn() async {
    final token = await _storage.getString(StorageKeys.accessToken);
    if (token == null || token.isEmpty) return false;
    if (_isExpired(token)) {
      await clear();
      return false;
    }
    return true;
  }

  Future<bool> hasSeenIntro() async =>
      await _storage.getBool(StorageKeys.introSeen) ?? false;

  Future<void> markIntroSeen() =>
      _storage.saveBool(StorageKeys.introSeen, true);

  /// Home if logged in, else Login if the intro was already shown, else Intro.
  Future<String> initialRoute() async {
    if (await isLoggedIn()) return RoutesName.homeScreen;
    if (await hasSeenIntro()) return RoutesName.logInScreen;
    return RoutesName.introScreen;
  }

  /// Removes the stored session (use for logout). Keeps the "intro seen" flag.
  Future<void> clear() async {
    await _storage.remove(StorageKeys.accessToken);
    await _storage.remove(StorageKeys.roles);
  }

  /// Reads the JWT `exp` claim. A token that can't be parsed counts as expired.
  bool _isExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload['exp'];
      // No `exp` claim = a non-expiring token; the server decides validity.
      if (exp == null) return false;
      if (exp is! num) return true;
      return DateTime.now().millisecondsSinceEpoch >= exp * 1000;
    } catch (_) {
      return true;
    }
  }
}
