import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheItem {
  final dynamic value;
  final DateTime? expiry;

  CacheItem({required this.value, this.expiry});

  bool get isExpired => expiry != null && DateTime.now().isAfter(expiry!);

  Map<String, dynamic> toJson() => {
        'value': value,
        'expiry': expiry?.toIso8601String(),
      };

  factory CacheItem.fromJson(Map<String, dynamic> json) {
    return CacheItem(
      value: json['value'],
      expiry: json['expiry'] != null ? DateTime.parse(json['expiry']) : null,
    );
  }
}

class CacheService {
  final SharedPreferences _prefs;
  final Map<String, CacheItem> _memoryCache = {};

  CacheService(this._prefs);

  Future<bool> saveData(String key, dynamic value, {Duration? ttl}) async {
    final expiry = ttl != null ? DateTime.now().add(ttl) : null;
    final item = CacheItem(value: value, expiry: expiry);
    
    // Update in-memory cache
    _memoryCache[key] = item;

    // Persist to SharedPreferences as JSON string
    return await _prefs.setString(key, jsonEncode(item.toJson()));
  }

  dynamic getData(String key) {
    // Check in-memory first
    if (_memoryCache.containsKey(key)) {
      final item = _memoryCache[key]!;
      if (!item.isExpired) {
        return item.value;
      } else {
        _memoryCache.remove(key);
        _prefs.remove(key); // Cleanup expired item
        return null;
      }
    }

    // Check SharedPreferences
    final jsonString = _prefs.getString(key);
    if (jsonString != null) {
      try {
        final Map<String, dynamic> json = jsonDecode(jsonString);
        final item = CacheItem.fromJson(json);
        if (!item.isExpired) {
          _memoryCache[key] = item; // Populate memory cache
          return item.value;
        } else {
          _prefs.remove(key); // Cleanup expired item
        }
      } catch (e) {
        // Fallback for primitive items previously saved without json encoding
        return jsonString; // or try int/bool etc if needed, but going forward all is JSON
      }
    }
    
    // Check primitive types if json decoding fails (legacy support)
    if (_prefs.containsKey(key)) {
       return _prefs.get(key);
    }

    return null;
  }
  
  String? getString(String key) => getData(key) as String?;
  bool? getBool(String key) => getData(key) as bool?;

  Future<bool> removeData(String key) async {
    _memoryCache.remove(key);
    return await _prefs.remove(key);
  }

  Future<bool> clearData() async {
    _memoryCache.clear();
    return await _prefs.clear();
  }
}
