import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'app_language';
  
  Locale _locale = const Locale('th', 'TH');
  
  Locale get locale => _locale;
  
  LanguageProvider() {
    _loadLanguage();
  }
  
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageKey) ?? 'th';
    _locale = Locale(languageCode, languageCode == 'th' ? 'TH' : 'US');
    notifyListeners();
  }
  
  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, locale.languageCode);
    notifyListeners();
  }
  
  Future<void> toggleLanguage() async {
    if (_locale.languageCode == 'th') {
      await setLocale(const Locale('en', 'US'));
    } else {
      await setLocale(const Locale('th', 'TH'));
    }
  }
  
  String get currentLanguageLabel {
    switch (_locale.languageCode) {
      case 'th':
        return '🇹🇭 ไทย';
      case 'en':
        return '🇺🇸 English';
      default:
        return '🇹🇭 ไทย';
    }
  }
  
  String get currentLanguageCode => _locale.languageCode;
  
  bool get isThai => _locale.languageCode == 'th';
  bool get isEnglish => _locale.languageCode == 'en';
}
