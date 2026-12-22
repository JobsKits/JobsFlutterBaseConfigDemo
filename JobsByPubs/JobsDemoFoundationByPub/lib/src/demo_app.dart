import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart'
    as legacy
    show
        ColorScheme,
        Material,
        MaterialType,
        TabBar,
        TabBarIndicatorSize,
        TabController,
        Theme,
        ThemeData,
        ThemeMode;
import 'package:flutter_localizations/flutter_localizations.dart'
    as legacy_localizations;
import 'package:shared_preferences/shared_preferences.dart';
import 'demo_colors.dart';
import 'demo_description.dart';
import 'demo_scale.dart';
import 'demo_strings.dart';
import 'demo_system_ui.dart';
import 'refresh_strings.dart';

// 作用：定义独立 Demo 应用壳、公共设置和主题入口。

const jobsDemoLocales = <Locale>[
  Locale('zh'),
  Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hant',
  ),
  Locale('bo'),
  Locale('en'),
  Locale('ja'),
  Locale('fr'),
  Locale('es'),
  Locale('de'),
  Locale('ru'),
  Locale('ko'),
];

const jobsDemoLanguageNames = <String>[
  '简体中文',
  '繁體中文',
  'བོད་ཡིག',
  'English',
  '日本語',
  'Français',
  'Español',
  'Deutsch',
  'Русский',
  '한국어',
];

const _legacyMaterialDelegate = _FallbackLocalizationDelegate(
  legacy_localizations.GlobalMaterialLocalizations.delegate,
);
const jobsDemoLocalizationDelegates = <LocalizationsDelegate<dynamic>>[
  _FallbackLocalizationDelegate(GlobalMaterialLocalizations.delegate),
  _FallbackLocalizationDelegate(GlobalCupertinoLocalizations.delegate),
  _legacyMaterialDelegate,
  _FallbackLocalizationDelegate(
    legacy_localizations.GlobalCupertinoLocalizations.delegate,
  ),
  legacy_localizations.GlobalWidgetsLocalizations.delegate,
];

// Flutter 没有内置藏文控件词典，现代控件与 GetX 的旧控件均回退英语。
class _FallbackLocalizationDelegate extends LocalizationsDelegate<Object> {
  const _FallbackLocalizationDelegate(this.delegate);

  final LocalizationsDelegate<Object> delegate;

  @override
  Type get type => delegate.type;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Object> load(Locale locale) =>
      delegate.load(delegate.isSupported(locale) ? locale : const Locale('en'));

  @override
  bool shouldReload(_FallbackLocalizationDelegate old) =>
      delegate != old.delegate;
}

enum JobsRefreshStyle { flutter, jobs }

class JobsDemoSettings extends ChangeNotifier {
  JobsDemoSettings({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('zh'),
    this.refreshStyle = JobsRefreshStyle.flutter,
    this.refreshHaptics = true,
    this.refreshSound = true,
  }) {
    JobsDemoStrings.registerTranslations(jobsRefreshTranslations);
  }

  ThemeMode themeMode;
  Locale locale;
  JobsRefreshStyle refreshStyle;
  bool refreshHaptics;
  bool refreshSound;
  // 风格只在当前演示会话中共享。鸿蒙和其它非 iOS 目标使用 Android 风格。
  static TargetPlatform get deviceUiPlatform =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? TargetPlatform.iOS
      : TargetPlatform.android;

  TargetPlatform _uiPlatform = deviceUiPlatform;
  TargetPlatform get uiPlatform => _uiPlatform;

  void setUiPlatform(TargetPlatform value) {
    if (_disposed || _uiPlatform == value) return;
    _uiPlatform = value;
    notifyListeners();
  }

  SharedPreferences? _prefs;
  bool _disposed = false;

  Future<void> init({
    ThemeMode? fallbackThemeMode,
    Locale? fallbackLocale,
  }) async {
    if (_disposed) return;
    final prefs = await SharedPreferences.getInstance();
    // 独立预览可能在原生偏好读取返回前已经关闭。
    if (_disposed) return;
    _prefs = prefs;
    final migrations = <Future<bool>>[];
    final mode = prefs.get('jobs_demo_theme');
    if (mode is int && mode >= 0 && mode < ThemeMode.values.length) {
      themeMode = ThemeMode.values[mode];
    } else if (fallbackThemeMode != null) {
      themeMode = fallbackThemeMode;
      migrations.add(
        prefs.setInt(
          'jobs_demo_theme',
          themeMode.index,
        ),
      );
    }
    final language = prefs.get('jobs_demo_locale');
    final savedLocale = jobsDemoLocales
        .where((value) => value.toLanguageTag() == language)
        .firstOrNull;
    if (savedLocale != null) {
      locale = savedLocale;
    } else if (fallbackLocale != null) {
      locale = fallbackLocale;
      migrations.add(
        prefs.setString(
          'jobs_demo_locale',
          locale.toLanguageTag(),
        ),
      );
    } else if (language is String) {
      locale = const Locale('zh');
    }
    final refresh = prefs.getString('jobs_demo_refresh_style');
    if (refresh != null) {
      refreshStyle = JobsRefreshStyle.values.firstWhere(
        (value) => value.name == refresh,
        orElse: () => JobsRefreshStyle.flutter,
      );
    }
    refreshHaptics = prefs.getBool('jobs_demo_refresh_haptics') ?? true;
    refreshSound = prefs.getBool('jobs_demo_refresh_sound') ?? true;
    if (migrations.isNotEmpty) await Future.wait(migrations);
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _prefs?.setInt('jobs_demo_theme', mode.index);
    notifyListeners();
  }

  void setLocale(Locale value) {
    locale = value;
    _prefs?.setString(
      'jobs_demo_locale',
      value.toLanguageTag(),
    );
    notifyListeners();
  }

  void setRefreshStyle(JobsRefreshStyle value) {
    refreshStyle = value;
    _prefs?.setString(
      'jobs_demo_refresh_style',
      value.name,
    );
    notifyListeners();
  }

  void setRefreshHaptics(bool value) {
    refreshHaptics = value;
    _prefs?.setBool(
      'jobs_demo_refresh_haptics',
      value,
    );
    notifyListeners();
  }

  void setRefreshSound(bool value) {
    refreshSound = value;
    _prefs?.setBool('jobs_demo_refresh_sound', value);
    notifyListeners();
  }
}

class JobsDemoScope extends InheritedNotifier<JobsDemoSettings> {
  const JobsDemoScope({
    super.key,
    required JobsDemoSettings settings,
    required super.child,
  }) : super(
         notifier: settings,
       );

  static JobsDemoSettings? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JobsDemoScope>()?.notifier;

  static JobsDemoSettings of(BuildContext context) => maybeOf(context)!;

  static TargetPlatform uiPlatformOf(BuildContext context) =>
      maybeOf(context)?.uiPlatform ?? JobsDemoSettings.deviceUiPlatform;
}

/// 只更新演示内容的主题，宿主导航器及原生通道继续使用真实系统。
class JobsDemoPlatformTheme extends StatelessWidget {
  const JobsDemoPlatformTheme({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final platform = JobsDemoScope.uiPlatformOf(context);
    final theme = Theme.of(context);
    final ios = platform == TargetPlatform.iOS;
    final scale = JobsDemoScale.of(context);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(scale.radius(10)),
    );
    // 两套 Theme 分别供独立 UI 包和仍使用 SDK 控件的旧 Demo 读取。
    return legacy.Theme(
      data: legacy.Theme.of(context).copyWith(platform: platform),
      child: Theme(
        data: theme.copyWith(
          platform: platform,
          splashFactory: ios ? NoSplash.splashFactory : theme.splashFactory,
          filledButtonTheme: ios
              ? FilledButtonThemeData(
                  style: (theme.filledButtonTheme.style ?? const ButtonStyle())
                      .copyWith(shape: WidgetStatePropertyAll(buttonShape)),
                )
              : theme.filledButtonTheme,
          outlinedButtonTheme: ios
              ? OutlinedButtonThemeData(
                  style:
                      (theme.outlinedButtonTheme.style ?? const ButtonStyle())
                          .copyWith(shape: WidgetStatePropertyAll(buttonShape)),
                )
              : theme.outlinedButtonTheme,
        ),
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            platform: platform,
          ),
          child: child,
        ),
      ),
    );
  }
}

const _demoFontFallbacks = [
  if (kIsWeb) 'packages/jobs_demo_foundation/NotoDemoCJK',
  'packages/jobs_demo_foundation/NotoTibetan',
];

ThemeData jobsDemoTheme(
  Brightness brightness, {
  JobsDemoScale? scale,
}) {
  final colors = ColorScheme.fromSeed(
    seedColor: JobsDemoColors.themeSeed,
    brightness: brightness,
    surface: JobsDemoColors.themeSurface(brightness),
  );
  final theme = ThemeData(
    useMaterial3: true,
    fontFamilyFallback: _demoFontFallbacks,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: const OutlineInputBorder(),
      contentPadding: EdgeInsets.symmetric(
        horizontal: scale?.width(16) ?? 16,
        vertical: scale?.height(16) ?? 16,
      ),
    ),
    cardTheme: const CardThemeData(
      margin: EdgeInsets.zero,
    ),
  );
  if (scale == null || scale.factor == 1) return theme;
  final typography = theme.typography;
  return theme.copyWith(
    typography: typography.copyWith(
      englishLike: typography.englishLike.apply(
        fontSizeFactor: scale.factor,
      ),
      dense: typography.dense.apply(
        fontSizeFactor: scale.factor,
      ),
      tall: typography.tall.apply(
        fontSizeFactor: scale.factor,
      ),
    ),
  );
}

/// extended_tabs 目前接收 Flutter SDK 旧版 TabController。
typedef JobsLegacyTabController = legacy.TabController;
typedef JobsLegacyTabBar = legacy.TabBar;
typedef JobsLegacyTabBarIndicatorSize = legacy.TabBarIndicatorSize;

Widget jobsLegacyTabSurface(BuildContext context, Widget child) =>
    Localizations.override(
      context: context,
      delegates: const [_legacyMaterialDelegate],
      child: legacy.Material(
        type: legacy.MaterialType.transparency,
        child: child,
      ),
    );

legacy.ThemeMode jobsLegacyThemeMode(ThemeMode mode) =>
    legacy.ThemeMode.values.byName(mode.name);

ThemeMode? jobsModernThemeMode(legacy.ThemeMode? mode) =>
    mode == null ? null : ThemeMode.values.byName(mode.name);

legacy.ThemeData jobsLegacyTheme(ThemeData theme) {
  final colors = theme.colorScheme;
  return legacy.ThemeData(
    useMaterial3: theme.useMaterial3,
    fontFamilyFallback: _demoFontFallbacks,
    colorScheme: legacy.ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: theme.brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      surface: colors.surface,
      onSurface: colors.onSurface,
    ),
    scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
  );
}

ThemeData? jobsModernTheme(legacy.ThemeData? theme) {
  if (theme == null) return null;
  final colors = theme.colorScheme;
  final appBar = theme.appBarTheme;
  return ThemeData(
    useMaterial3: theme.useMaterial3,
    fontFamilyFallback: _demoFontFallbacks,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: theme.brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      surface: colors.surface,
      onSurface: colors.onSurface,
    ),
    scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
    appBarTheme: AppBarTheme(
      backgroundColor: appBar.backgroundColor,
      foregroundColor: appBar.foregroundColor,
      titleTextStyle: appBar.titleTextStyle,
    ),
  );
}

/// GetX 的路由仍依赖 SDK 主题；新版页面从同一导航器读取新版主题。
Widget jobsModernGetBuilder(
  BuildContext context,
  Widget? child, {
  ThemeData? light,
  ThemeData? dark,
}) {
  final brightness = switch (JobsDemoScope.maybeOf(context)?.themeMode) {
    ThemeMode.dark => Brightness.dark,
    ThemeMode.light => Brightness.light,
    ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    null => legacy.Theme.of(context).brightness,
  };
  return Theme(
    data:
        (brightness == Brightness.dark ? dark : light) ??
        jobsDemoTheme(
          brightness,
          scale: JobsDemoScale.of(context),
        ),
    child: AnnotatedRegion(
      value: jobsDemoSystemOverlayStyle(brightness),
      child: ScaffoldMessenger(
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

/// 独立文件预览壳；页面嵌入宿主时直接使用页面 Widget，避免嵌套 MaterialApp。
class JobsDemoApp extends StatefulWidget {
  const JobsDemoApp({
    super.key,
    required this.home,
    this.title = 'Jobs Demo',
    this.settings,
    this.showSettings = true,
    this.description,
  });
  final Widget home;
  final String title;
  final JobsDemoSettings? settings;
  final bool showSettings;
  final String? description;
  @override
  State<JobsDemoApp> createState() => _JobsDemoAppState();
}

class _JobsDemoAppState extends State<JobsDemoApp> {
  late final JobsDemoSettings settings = widget.settings ?? JobsDemoSettings();
  @override
  void initState() {
    super.initState();
    if (widget.settings == null) settings.init();
  }

  @override
  void dispose() {
    if (widget.settings == null) settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => JobsDemoScope(
    settings: settings,
    child: ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: widget.title,
        locale: settings.locale,
        theme: jobsDemoTheme(
          Brightness.light,
          scale: JobsDemoScale.of(context),
        ),
        darkTheme: jobsDemoTheme(
          Brightness.dark,
          scale: JobsDemoScale.of(context),
        ),
        themeMode: settings.themeMode,
        supportedLocales: jobsDemoLocales,
        localizationsDelegates: jobsDemoLocalizationDelegates,
        builder: (context, child) {
          final theme = Theme.of(context);
          return AnnotatedRegion(
            value: jobsDemoSystemOverlayStyle(theme.brightness),
            child: legacy.Theme(
              data: jobsLegacyTheme(theme),
              child: JobsDemoPlatformTheme(
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
        home: Builder(
          builder: (context) {
            final scale = JobsDemoScale.of(context);
            return Scaffold(
              body: widget.description == null
                  ? widget.home
                  : JobsDemoDescription(
                      text: widget.description!,
                      child: widget.home,
                    ),
              bottomNavigationBar: widget.showSettings
                  ? SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: scale.width(16),
                          vertical: scale.height(6),
                        ),
                        child: TextButton.icon(
                          onPressed: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => JobsDemoScope(
                              settings: settings,
                              child: const JobsDemoSettingsPanel(),
                            ),
                          ),
                          icon: const Icon(Icons.tune),
                          label: Text(tr(context, '演示设置')),
                        ),
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    ),
  );
}

class JobsDemoSettingsPanel extends StatelessWidget {
  const JobsDemoSettingsPanel({
    super.key,
    this.scrollable = true,
  });
  final bool scrollable;
  @override
  Widget build(BuildContext context) {
    final settings = JobsDemoScope.of(context);
    final scale = JobsDemoScale.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        physics: scrollable ? null : const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(scale.radius(20)),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr(context, '主题')),
            subtitle: Text(
              tr(
                context,
                ['跟随系统', '白天', '黑夜'][settings.themeMode.index],
              ),
            ),
            trailing: const Icon(Icons.swap_horiz),
            onTap: () {
              final modes = ThemeMode.values;
              final nextIndex = (settings.themeMode.index + 1) % modes.length;
              settings.setThemeMode(modes[nextIndex]);
            },
          ),
          SizedBox(
            height: scale.height(24),
          ),
          Text(
            tr(context, '语言'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(
            height: scale.height(12),
          ),
          Wrap(
            spacing: scale.width(8),
            runSpacing: scale.height(8),
            children: List.generate(
              jobsDemoLocales.length,
              (index) => ChoiceChip(
                label: Text(jobsDemoLanguageNames[index]),
                selected: settings.locale == jobsDemoLocales[index],
                onSelected: (_) => settings.setLocale(jobsDemoLocales[index]),
              ),
            ),
          ),
          SizedBox(
            height: scale.height(24),
          ),
          const JobsControlStyleSettings(),
        ],
      ),
    );
  }
}

/// 主工程与独立 Demo 共用同一组选项，切换立即作用于已有页面。
class JobsControlStyleSettings extends StatelessWidget {
  const JobsControlStyleSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = JobsDemoScope.of(context);
    final scale = JobsDemoScale.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, '全局控件样式'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(
          height: scale.height(12),
        ),
        Text(tr(context, '下拉刷新')),
        SizedBox(
          height: scale.height(8),
        ),
        Wrap(
          spacing: scale.width(8),
          runSpacing: scale.height(8),
          children: [
            for (final style in JobsRefreshStyle.values)
              ChoiceChip(
                label: Text(
                  tr(
                    context,
                    style == JobsRefreshStyle.flutter
                        ? 'Flutter 默认'
                        : 'Jobs 封装',
                  ),
                ),
                selected: settings.refreshStyle == style,
                onSelected: (_) => settings.setRefreshStyle(style),
              ),
          ],
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(tr(context, '刷新触觉反馈')),
          value: settings.refreshHaptics,
          onChanged: settings.setRefreshHaptics,
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(tr(context, '刷新提示音')),
          value: settings.refreshSound,
          onChanged: settings.setRefreshSound,
        ),
      ],
    );
  }
}
