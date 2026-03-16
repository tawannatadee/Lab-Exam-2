import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hive_flutter/hive_flutter.dart';
import '../core/error/exceptions.dart';
import '../core/constants/app_constants.dart';

// Import path_provider only for non-web platforms
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';

class CacheService {
  static CacheService? _instance;
  static const String _cacheBoxName = 'cache_box';
  static const String _settingsBoxName = 'settings_box';

  late Box _cacheBox;
  late Box _settingsBox;

  CacheService._internal();

  factory CacheService() {
    _instance ??= CacheService._internal();
    return _instance!;
  }

  Future<void> init() async {
    try {
      if (!kIsWeb) {
        final appDocumentDir = await getApplicationDocumentsDirectory();
        Hive.init(appDocumentDir.path);
      } else {
        await Hive.initFlutter();
      }

      _cacheBox = await Hive.openBox(_cacheBoxName);
      _settingsBox = await Hive.openBox(_settingsBoxName);
    } catch (e) {
      throw CacheException('Failed to initialize cache service: $e');
    }
  }

  // Cache operations for API responses
  Future<void> cacheResponse({
    required String key,
    required dynamic data,
    Duration? expiry,
  }) async {
    try {
      final expiryTime = expiry != null
          ? DateTime.now().add(expiry).millisecondsSinceEpoch
          : null;

      await _cacheBox.put(key, {
        'data': data,
        'expiry': expiryTime,
        'cached_at': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw CacheException('Failed to cache response: $e');
    }
  }

  Future<T?> getCachedResponse<T>(String key) async {
    try {
      final cached = _cacheBox.get(key);
      if (cached == null) return null;

      final expiry = cached['expiry'] as int?;
      if (expiry != null && DateTime.now().millisecondsSinceEpoch > expiry) {
        await _cacheBox.delete(key);
        return null;
      }

      return cached['data'] as T?;
    } catch (e) {
      throw CacheException('Failed to get cached response: $e');
    }
  }

  Future<void> clearCache() async {
    try {
      await _cacheBox.clear();
    } catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }

  Future<void> removeCachedItem(String key) async {
    try {
      await _cacheBox.delete(key);
    } catch (e) {
      throw CacheException('Failed to remove cached item: $e');
    }
  }

  // Settings operations
  Future<void> saveThemeMode(String themeMode) async {
    try {
      await _settingsBox.put(AppConstants.themeKey, themeMode);
    } catch (e) {
      throw CacheException('Failed to save theme mode: $e');
    }
  }

  Future<String?> getThemeMode() async {
    try {
      return _settingsBox.get(AppConstants.themeKey) as String?;
    } catch (e) {
      throw CacheException('Failed to get theme mode: $e');
    }
  }

  Future<void> saveLanguage(String language) async {
    try {
      await _settingsBox.put(AppConstants.languageKey, language);
    } catch (e) {
      throw CacheException('Failed to save language: $e');
    }
  }

  Future<String?> getLanguage() async {
    try {
      return _settingsBox.get(AppConstants.languageKey) as String?;
    } catch (e) {
      throw CacheException('Failed to get language: $e');
    }
  }

  Future<void> setFirstLaunch(bool isFirstLaunch) async {
    try {
      await _settingsBox.put(AppConstants.firstLaunchKey, isFirstLaunch);
    } catch (e) {
      throw CacheException('Failed to set first launch: $e');
    }
  }

  Future<bool> isFirstLaunch() async {
    try {
      return _settingsBox.get(AppConstants.firstLaunchKey, defaultValue: true)
          as bool;
    } catch (e) {
      throw CacheException('Failed to get first launch: $e');
    }
  }

  Future<void> close() async {
    try {
      await _cacheBox.close();
      await _settingsBox.close();
    } catch (e) {
      throw CacheException('Failed to close cache service: $e');
    }
  }
}
