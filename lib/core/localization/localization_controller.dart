import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationController extends GetxController {
  static LocalizationController get to => Get.find();

  final SharedPreferences _prefs;
  final String _langKey = 'lang_code';

  LocalizationController(this._prefs) {
    _loadCurrentLanguage();
  }

  final Rx<Locale> _currentLocale = const Locale('ar', 'SA').obs;
  Locale get currentLocale => _currentLocale.value;
  bool get isArabic => currentLocale.languageCode == 'ar';

  void _loadCurrentLanguage() {
    final langCode = _prefs.getString(_langKey);
    // Setting Arabic as the default fallback
    if (langCode == 'en') {
      _currentLocale.value = const Locale('en', 'US');
    } else {
      _currentLocale.value = const Locale('ar', 'SA');
    }
  }

  Future<void> changeLanguage(String langCode) async {
    final locale = langCode == 'ar' ? const Locale('ar', 'SA') : const Locale('en', 'US');
    _currentLocale.value = locale;
    await _prefs.setString(_langKey, langCode);
    Get.updateLocale(locale);
  }

  void toggleLanguage() {
    if (isArabic) {
      changeLanguage('en');
    } else {
      changeLanguage('ar');
    }
  }
}
