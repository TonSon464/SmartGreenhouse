import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  static const _key = 'app_locale';

  /// `null` means "follow the device language".
  static final ValueNotifier<Locale?> locale = ValueNotifier<Locale?>(null);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code == 'en' || code == 'th') {
      locale.value = Locale(code!);
    }
  }

  static Future<void> set(String code) async {
    locale.value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }

  static Future<void> toggle() async {
    final current = locale.value?.languageCode ??
        PlatformDispatcher.instance.locale.languageCode;
    await set(current == 'th' ? 'en' : 'th');
  }
}
