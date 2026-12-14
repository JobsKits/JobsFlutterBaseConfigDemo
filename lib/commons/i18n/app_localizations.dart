import 'package:intl/date_symbol_data_local.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoStrings;

export 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show
        JobsDemoStrings,
        jobsDemoLanguageNames,
        jobsDemoLocales,
        jobsDemoLocalizationDelegates,
        tr;

// 作用：登记启动提示翻译，并准备日期格式等本地化数据。

abstract final class AppLocalizations {
  static const starting = '正在启动';
  static const startupFailed = '初始化失败';
  static const retry = '重试启动';

  static void registerStartupStrings() {
    JobsDemoStrings.registerTranslations(_startupTranslations);
  }

  static Future<void> initializeDates() => initializeDateFormatting();
}

const _startupTranslations = <String, List<String>>{
  AppLocalizations.starting: [
    '正在启动',
    '正在啟動',
    'འགོ་སློང་བཞིན་པ།',
    'Starting',
    '起動中',
    'Démarrage',
    'Iniciando',
    'Wird gestartet',
    'Запуск',
    '시작 중',
  ],
  AppLocalizations.startupFailed: [
    '初始化失败',
    '初始化失敗',
    'འགོ་སྒྲིག་མ་ཐུབ།',
    'Could not start the app',
    '初期化に失敗しました',
    'Échec du démarrage',
    'No se pudo iniciar la aplicación',
    'Die App konnte nicht gestartet werden',
    'Не удалось запустить приложение',
    '앱을 시작할 수 없습니다',
  ],
  AppLocalizations.retry: [
    '重试启动',
    '重試啟動',
    'བསྐྱར་དུ་འགོ་སློང་།',
    'Retry',
    '再試行',
    'Réessayer',
    'Reintentar',
    'Erneut versuchen',
    'Повторить',
    '다시 시도',
  ],
};
