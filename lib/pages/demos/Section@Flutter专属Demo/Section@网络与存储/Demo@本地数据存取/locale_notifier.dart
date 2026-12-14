import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@本地数据存取/sp_util.dart';

// 作用：维护当前语言设置，并通知依赖该设置的界面重建。

/// Provider 语言切换通知器
class LocaleNotifier extends ChangeNotifier {
  Locale _locale = const Locale('zh');
  Locale get locale => _locale;

  LocaleNotifier() {
    _load();
  }

  void _load() {
    final langCode = SpUtil.getString('app_language');
    if (langCode != null) {
      _locale = Locale(langCode);
      notifyListeners();
    }
  }

  void updateLocale(Locale locale) {
    _locale = locale;
    SpUtil.setString(
      'app_language',
      locale.languageCode,
    );
    notifyListeners();
  }
}
