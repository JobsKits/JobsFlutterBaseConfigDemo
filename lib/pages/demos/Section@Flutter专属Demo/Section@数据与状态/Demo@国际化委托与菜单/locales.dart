import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

// 作用：提供中英日文案、语言菜单和加载翻译的本地化委托。

class AppLocalizations {
  static AppLocalizations? _instance;
  static AppLocalizations get instance => _instance ??= AppLocalizations();

  static const List<String> supportedLocales = ['zh', 'en', 'ja'];

  String get hello {
    switch (Intl.getCurrentLocale()) {
      case 'zh':
        return '你好';
      case 'ja':
        return 'こんにちは';
      case 'en':
      default:
        return 'Hello';
    }
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final previous = Intl.defaultLocale;
    legacyOnDispose(() => Intl.defaultLocale = previous);
    Intl.defaultLocale = locale.languageCode;
    return AppLocalizations.instance;
  }

  // locale 改变时框架会调用 load。这里回答的是同一个 locale 换用新委托时是否也要重新加载。
  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

List<PopupMenuItem<Locale>> getLocaleMenuItems() {
  return AppLocalizations.supportedLocales.map((String code) {
    return PopupMenuItem<Locale>(
      value: Locale(code),
      child: LegacyText(code.toUpperCase()),
    );
  }).toList();
}
