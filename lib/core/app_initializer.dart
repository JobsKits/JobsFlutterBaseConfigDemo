import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../demos/Demo@本地数据存取/sp_util.dart';

class AppInitializer {
  static Future<JobsDemoSettings> init() async {
    final prefs = await SharedPreferences.getInstance();
    await SpUtil.init();
    final legacyMode = prefs.get('theme_mode');
    final settings = JobsDemoSettings();
    await settings.init(
      fallbackThemeMode:
          legacyMode is int &&
              legacyMode >= 0 &&
              legacyMode < ThemeMode.values.length
          ? ThemeMode.values[legacyMode]
          : null,
      fallbackLocale:
          _legacyLocale(prefs.get('app_language')) ??
          _legacyLocale(prefs.get('currentLanguageType')),
    );
    return settings;
  }

  static Locale? _legacyLocale(Object? value) {
    if (value is! String) return null;
    final parts = value.trim().replaceAll('_', '-').toLowerCase().split('-');
    final language = parts.first;
    if (language == 'zh' &&
        parts.skip(1).any(const {'hant', 'tw', 'hk', 'mo'}.contains)) {
      return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    }
    return jobsDemoLocales
        .where(
          (locale) =>
              locale.languageCode == language && locale.scriptCode == null,
        )
        .firstOrNull;
  }
}
