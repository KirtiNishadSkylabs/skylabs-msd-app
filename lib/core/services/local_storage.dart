import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  Future<SharedPreferences> get _pref async => SharedPreferences.getInstance();

  Future<void> saveString(String key, String value) async {
    final prefs = await _pref;
    await prefs.setString(key, value);
  }

  Future<void> saveInt(String key, int value) async {
    final prefs = await _pref;
    await prefs.setInt(key, value);
  }

  Future<void> saveBool(String key, bool value) async {
    final prefs = await _pref;
    await prefs.setBool(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await _pref;
    return prefs.getString(key);
  }

  Future<int?> getInt(String key) async {
    final prefs = await _pref;
    return prefs.getInt(key);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await _pref;
    return prefs.getBool(key);
  }

  Future<void> remove(String key) async {
    final prefs = await _pref;
    await prefs.remove(key);
  }
}
