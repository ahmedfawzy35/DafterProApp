import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  final SharedPreferences _prefs;

  const CacheService(this._prefs);

  Future<bool> saveData(String key, dynamic value) async {
    if (value is String) return await _prefs.setString(key, value);
    if (value is int) return await _prefs.setInt(key, value);
    if (value is bool) return await _prefs.setBool(key, value);
    if (value is double) return await _prefs.setDouble(key, value);
    return false;
  }

  dynamic getData(String key) {
    return _prefs.get(key);
  }
  
  String? getString(String key) => _prefs.getString(key);
  bool? getBool(String key) => _prefs.getBool(key);

  Future<bool> removeData(String key) async {
    return await _prefs.remove(key);
  }

  Future<bool> clearData() async {
    return await _prefs.clear();
  }
}
