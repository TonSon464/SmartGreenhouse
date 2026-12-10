import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';

class AppConfig {
  static const _key = 'greenhouse_base_url';
  static String? _cached;
  static bool _hasSaved = false;

  /// True when the user has connected to a board at least once.
  static bool get hasSavedUrl => _hasSaved;

  /// The last saved address, or the build-time default on first run.
  static String get savedUrl => _cached ?? AppConstants.defaultBaseUrl;

  static Future<String> load() async {
    if (_cached != null) return _cached!;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    _hasSaved = saved != null && saved.isNotEmpty;
    _cached = _hasSaved ? saved : AppConstants.defaultBaseUrl;
    AppConstants.baseUrl = _cached!;
    return _cached!;
  }

  static Future<void> setBaseUrl(String url) async {
    final clean = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.isEmpty) return;
    _cached = clean;
    _hasSaved = true;
    AppConstants.baseUrl = clean;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, clean);
  }

  static Future<void> clear() async {
    _cached = null;
    _hasSaved = false;
    AppConstants.baseUrl = AppConstants.defaultBaseUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
