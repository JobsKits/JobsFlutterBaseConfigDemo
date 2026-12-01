import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoApp, CupertinoIcons, CupertinoPageRoute, CupertinoThemeData;
// 旧 GetX 控件仍读取 SDK 版本的 Material 主题和消息宿主。
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/global_observer.dart';

import 'catalog_repository.dart';
import 'demo_collections.dart';
import 'hub_catalog.dart';
import 'home_layout.dart';
import 'home_strings.dart';
import 'home_floating_controls.dart';
import 'home_floating_strings.dart';
import 'world_clock_page.dart';

import 'interop_strings.dart';
import 'extra_strings.dart';
import 'legacy_catalog.dart';
import 'lab_strings.dart';
import 'ui_parity_strings.dart';
import 'platform_catalog.dart';
import 'platform_strings.dart';
import 'geometry_strings.dart';
import 'interaction_strings.dart';
import 'workflow_strings.dart';
import 'render_strings.dart';
import '../demos/Demo@离线文字识别/识别文案.dart';
import '../demos/Demo@状态管理/state_management_demo.dart'
    show registerStateManagementStrings;
import '../demos/Demo@应用间跳转/应用间跳转.dart' show registerInterAppLaunchStrings;
import '../demos/Demo@启动与路由演示/startup_routing_demo.dart'
    show registerStartupRoutingStrings;
import '../demos/Demo@系统栏样式/系统栏样式.dart'
    show registerSystemUiOverlayStyleTranslations;
import '../demos/Demo@加载提示/loading_feedback_demo.dart'
    show registerLoadingFeedbackStrings;
import '../demos/Demo@UILabel文字旋转/UILabel文字旋转.dart'
    show registerLabelRotationStrings;
import '../demos/Demo@带小圆点文本及对齐/带小圆点文本及对齐.dart' show registerBulletTextStrings;

part 'home_page.dart';
part 'home_navigation.dart';

/// 三种 App 宿主共用页面和设置。启动时选定宿主以保留单一导航树。
enum JobsAppHost {
  material,
  cupertino,
  get;

  static JobsAppHost fromName(String name) => switch (name) {
    'material' => material,
    'cupertino' => cupertino,
    'get' => get,
    _ => throw ArgumentError.value(
      name,
      'JOBS_APP_HOST',
      '使用 material、cupertino 或 get',
    ),
  };

  PageRoute<void> page(WidgetBuilder builder, {String? name}) {
    final settings = RouteSettings(name: name);
    return this == JobsAppHost.cupertino
        ? CupertinoPageRoute<void>(settings: settings, builder: builder)
        : MaterialPageRoute<void>(settings: settings, builder: builder);
  }
}

bool _translationsRegistered = false;

/// 装载主目录、公共骨架与各功能 Demo 的本地多语言词条。
void registerDemoHubTranslations() {
  if (_translationsRegistered) return;
  registerOCRTranslations();
  registerStateManagementStrings();
  registerInterAppLaunchStrings();
  registerStartupRoutingStrings();
  registerSystemUiOverlayStyleTranslations();
  registerLoadingFeedbackStrings();
  registerDemoCollectionStrings();
  registerLabelRotationStrings();
  registerBulletTextStrings();
  registerDemoDirectoryStrings();
  JobsDemoStrings.registerTranslations(homeTranslations);
  JobsDemoStrings.registerTranslations(homeFloatingTranslations);
  JobsDemoStrings.registerTranslations(labTranslations);
  JobsDemoStrings.registerTranslations(interopTranslations);
  JobsDemoStrings.registerTranslations(extraTranslations);
  JobsDemoStrings.registerTranslations(uiParityTranslations);
  JobsDemoStrings.registerTranslations(platformTranslations);
  registerGeometryTranslations();
  JobsDemoStrings.registerTranslations(interactionTranslations);
  JobsDemoStrings.registerTranslations(workflowTranslations);
  registerRenderTranslations();
  _translationsRegistered = true;
}

class DemoHubApp extends StatefulWidget {
  const DemoHubApp({
    super.key,
    required this.settings,
    this.host = JobsAppHost.get,
    this.repository,
    this.splashDuration = const Duration(seconds: 2),
    this.builder,
    this.onLifecycleStateChanged,
    this.onReturnToForeground,
  });
  final JobsDemoSettings settings;
  final JobsAppHost host;
  final CatalogRepository? repository;
  final Duration splashDuration;

  /// 在全局主题与本地化环境下包装导航器。
  final TransitionBuilder? builder;
  final ValueChanged<AppLifecycleState>? onLifecycleStateChanged;
  final VoidCallback? onReturnToForeground;

  @override
  State<DemoHubApp> createState() => _DemoHubAppState();
}

class _DemoHubAppState extends State<DemoHubApp> {
  late final repository = widget.repository ?? CatalogRepository();
  final routeObserver = GlobalRouteObserver();
  late final getObserver = GetObserver(null, Get.routing);
  late final AppLifecycleListener _lifecycle;
  bool _wasInBackground = false;

  @override
  void initState() {
    super.initState();
    registerDemoHubTranslations();
    if (widget.host != JobsAppHost.get) {
      // Flutter 原生宿主也给旧 .tr 文案提供 GetX 的初始语言。
      Get.locale = widget.settings.locale;
    }
    _lifecycle = AppLifecycleListener(onStateChange: _handleLifecycle);
    widget.settings.addListener(syncLocale);
  }

  void _handleLifecycle(AppLifecycleState state) {
    widget.onLifecycleStateChanged?.call(state);
    if (state == AppLifecycleState.paused) {
      _wasInBackground = true;
    } else if (state == AppLifecycleState.resumed && _wasInBackground) {
      // 首次启动已有初始化。仅在真正离开前台后执行恢复动作。
      _wasInBackground = false;
      widget.onReturnToForeground?.call();
    }
  }

  void syncLocale() {
    if (Get.locale != widget.settings.locale) {
      unawaited(Get.updateLocale(widget.settings.locale));
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.settings.removeListener(syncLocale);
    if (widget.repository == null) repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => JobsDemoScope(
    settings: widget.settings,
    child: AnimatedBuilder(
      animation: widget.settings,
      builder: (context, _) {
        final scale = JobsDemoScale.of(context);
        final light = jobsDemoTheme(Brightness.light, scale: scale);
        final dark = jobsDemoTheme(Brightness.dark, scale: scale);
        return _buildHost(context, light, dark);
      },
    ),
  );

  Widget _buildHost(BuildContext context, ThemeData light, ThemeData dark) {
    const title = 'Jobs Flutter';
    final settings = widget.settings;
    final lightLegacy = jobsLegacyTheme(light);
    final darkLegacy = jobsLegacyTheme(dark);
    final legacyThemeMode = jobsLegacyThemeMode(settings.themeMode);
    final brightness = switch (settings.themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    final theme = brightness == Brightness.dark ? dark : light;
    final observers = [
      // GetMaterialApp 自带观察器。原生宿主给同一个导航器补上旧 Get API 使用的路由信息。
      if (widget.host != JobsAppHost.get) getObserver,
      if (kDebugMode) routeObserver,
    ];
    final routes = <String, WidgetBuilder>{
      '/widget': (context) => platformDemos
          .firstWhere((entry) => entry.id == 'platform-widget')
          .builder(context),
    };
    final home = DemoSplash(
      host: widget.host,
      duration: widget.splashDuration,
      next: () => DemoHome(repository: repository, host: widget.host),
    );
    Widget buildContent(BuildContext context, Widget? child) {
      final appBuilder = widget.builder;
      final content = jobsModernGetBuilder(
        context,
        appBuilder == null
            ? child
            : Builder(builder: (context) => appBuilder(context, child)),
        light: light,
        dark: dark,
      );
      if (widget.host == JobsAppHost.get) return content;
      // Flutter 原生宿主为旧 Get 控件补齐兼容环境，共用一个导航器。
      return legacy.Theme(
        data: brightness == Brightness.dark ? darkLegacy : lightLegacy,
        child: legacy.ScaffoldMessenger(
          key: Get.rootController.scaffoldMessengerKey,
          child: content,
        ),
      );
    }

    switch (widget.host) {
      case JobsAppHost.material:
        // MaterialApp 接收独立明暗主题，并用 themeMode 选择当前主题。
        return MaterialApp(
          title: title,
          debugShowCheckedModeBanner: false,
          navigatorKey: Get.key,
          navigatorObservers: observers,
          locale: settings.locale,
          supportedLocales: jobsDemoLocales,
          localizationsDelegates: jobsDemoLocalizationDelegates,
          theme: light,
          darkTheme: dark,
          themeMode: settings.themeMode,
          builder: buildContent,
          routes: routes,
          home: home,
        );
      case JobsAppHost.cupertino:
        // CupertinoApp 只有一份 theme，根据恢复出的主题模式选择有效明暗。
        return CupertinoApp(
          title: title,
          debugShowCheckedModeBanner: false,
          navigatorKey: Get.key,
          navigatorObservers: observers,
          locale: settings.locale,
          supportedLocales: jobsDemoLocales,
          localizationsDelegates: jobsDemoLocalizationDelegates,
          routes: routes,
          theme: CupertinoThemeData(
            brightness: brightness,
            primaryColor: theme.colorScheme.primary,
            primaryContrastingColor: theme.colorScheme.onPrimary,
            barBackgroundColor: theme.colorScheme.surface,
            scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
          ),
          builder: buildContent,
          home: home,
        );
      case JobsAppHost.get:
        // 原有 GetX 宿主保留 GetPage 注册及 GetMaterialApp 的路由管理。
        return GetMaterialApp(
          title: title,
          debugShowCheckedModeBanner: false,
          navigatorObservers: observers,
          locale: settings.locale,
          supportedLocales: jobsDemoLocales,
          localizationsDelegates: jobsDemoLocalizationDelegates,
          theme: lightLegacy,
          darkTheme: darkLegacy,
          themeMode: legacyThemeMode,
          builder: buildContent,
          getPages: [
            for (final route in routes.entries)
              GetPage(name: route.key, page: () => route.value(context)),
          ],
          home: home,
        );
    }
  }
}

class DemoSplash extends StatefulWidget {
  const DemoSplash({
    super.key,
    required this.next,
    this.host = JobsAppHost.get,
    this.duration = const Duration(seconds: 2),
    this.destinationName = '/home',
  });
  final Widget Function() next;
  final JobsAppHost host;
  final Duration duration;
  final String destinationName;
  @override
  State<DemoSplash> createState() => _DemoSplashState();
}

class _DemoSplashState extends State<DemoSplash> {
  Timer? timer;
  bool leaving = false;
  @override
  void initState() {
    super.initState();
    timer = Timer(widget.duration, leave);
  }

  void leave() {
    if (!mounted || leaving) return;
    leaving = true;
    timer?.cancel();
    Navigator.of(context).pushReplacement(
      widget.host.page((_) => widget.next(), name: widget.destinationName),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      key: const ValueKey('splash'),
      backgroundColor: jobsDemoSystemOverlayStyle(theme.brightness)
          .statusBarColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: demoScale.height(12),
              right: demoScale.width(16),
              child: TextButton(
                onPressed: leave,
                child: Text(tr(context, '跳过')),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Jobs',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(height: demoScale.height(8)),
                  Text(
                    'Flutter',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(height: demoScale.height(24)),
                  Text(
                    tr(context, '功能实验室'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: demoScale.height(40)),
                  FilledButton(
                    onPressed: leave,
                    child: Text(tr(context, '开始探索')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashDone extends StatelessWidget {
  const _SplashDone();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, '开屏演示'))),
    body: Center(
      child: FilledButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tr(context, '开始探索')),
      ),
    ),
  );
}
