import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoApp,
        CupertinoIcons,
        CupertinoNavigationBar,
        CupertinoPageRoute,
        CupertinoThemeData;
// 旧 GetX 控件仍读取 SDK 版本的 Material 主题和消息宿主。
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:get/get.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    hide JobsDemoStrings, jobsDemoLocales, jobsDemoLocalizationDelegates, tr;
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show GlobalRouteObserver;
import 'package:shared_preferences/shared_preferences.dart';
import '../../commons/index.dart';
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
import '../demos/Section@系统能力与硬件通信/Demo@离线文字识别/识别文案.dart';
import '../demos/Section@状态管理/Demo@状态管理/state_management_demo.dart'
    show registerStateManagementStrings;
import '../demos/Section@系统能力与硬件通信/Demo@应用间跳转/应用间跳转.dart' show registerInterAppLaunchStrings;
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@启动与路由演示/startup_routing_demo.dart'
    show registerStartupRoutingStrings;
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart'
    show registerSystemUiOverlayStyleTranslations;
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart'
    show registerLoadingFeedbackStrings;
import '../demos/Section@Label/Demo@UILabel文字旋转/UILabel文字旋转.dart'
    show registerLabelRotationStrings;
import '../demos/Section@Label/Demo@带小圆点文本及对齐/带小圆点文本及对齐.dart' show registerBulletTextStrings;
import '../demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart' show registerAdaptiveUiStrings;

part 'home_page.dart';
part 'home_navigation.dart';

// 作用：搭建功能实验室的应用宿主，并连接主题、语言、路由和生命周期。

/// 正式入口使用 GetX 自适应宿主。固定宿主供容器对照和测试使用。
enum JobsAppHost {
  material,
  cupertino,
  get;

  bool get usesCupertino =>
      this == cupertino || (this == get && useCupertinoUi);

  // PageRoute 同时保存页面构建函数和导航动效。Navigator 压入该路由时，
  // 会用新页面的 BuildContext 调用 builder，页面从这里获得主题和语言。
  PageRoute<void> page(
    WidgetBuilder builder, {
    String? name,
  }) {
    final settings = RouteSettings(
      name: name,
    );
    return usesCupertino
        ? CupertinoPageRoute<void>(
            settings: settings,
            builder: builder,
          )
        : MaterialPageRoute<void>(
            settings: settings,
            builder: builder,
          );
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
  registerAdaptiveUiStrings();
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
    this.splashDuration = AppConfig.splashDuration,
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
  final _settingsOwner = Object();
  bool _wasInBackground = false;

  @override
  void initState() {
    super.initState();
    registerDemoHubTranslations();
    AppBindings.bindSettings(
      widget.settings,
      owner: _settingsOwner,
    );
    // AppLifecycleListener 监听引擎交给 Flutter 的前后台状态。
    // State 销毁时需要 dispose，避免旧宿主继续接收通知。
    _lifecycle = AppLifecycleListener(
      onStateChange: _handleLifecycle,
    );
  }

  @override
  void didUpdateWidget(covariant DemoHubApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.settings, widget.settings)) {
      Get.find<AppSettingsController>().attach(widget.settings);
    }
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

  @override
  void dispose() {
    _lifecycle.dispose();
    AppBindings.unbindSettings(_settingsOwner);
    if (widget.repository == null) repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<AppSettingsController>(
    builder: (controller) => JobsDemoScope(
      settings: controller.settings,
      child: Builder(
        builder: (context) {
          final scale = AppSizes.scaleOf(context);
          final light = AppTheme.light(
            scale: scale,
          );
          final dark = AppTheme.dark(
            scale: scale,
          );
          return _buildHost(context, light, dark);
        },
      ),
    ),
  );

  Widget _buildHost(
    BuildContext context,
    ThemeData light,
    ThemeData dark,
  ) {
    const title = AppConfig.appName;
    final settings = widget.settings;
    final lightLegacy = jobsLegacyTheme(light);
    final darkLegacy = jobsLegacyTheme(dark);
    final legacyThemeMode = jobsLegacyThemeMode(settings.themeMode);
    final brightness = AppTheme.brightness(
      settings.themeMode,
      MediaQuery.platformBrightnessOf(context),
    );
    final theme = brightness == Brightness.dark ? dark : light;
    final observers = [
      // GetMaterialApp 自带观察器。原生宿主给同一个导航器补上旧 Get API 使用的路由信息。
      if (widget.host != JobsAppHost.get) getObserver,
      if (kDebugMode) routeObserver,
    ];
    final routes = <String, WidgetBuilder>{
      '/widget': (context) => platformDemos
          .firstWhere((entry) => entry.id == 'platform-widget')
          .buildPage(context),
    };
    final home = DemoSplash(
      host: widget.host,
      duration: widget.splashDuration,
      next: () => DemoHome(
        repository: repository,
        host: widget.host,
      ),
    );
    Widget buildContent(BuildContext context, Widget? child) {
      final appBuilder = widget.builder;
      final content = jobsModernGetBuilder(
        context,
        appBuilder == null
            ? child
            : Builder(
                builder: (context) => appBuilder(context, child),
              ),
        light: light,
        dark: dark,
      );
      if (widget.host == JobsAppHost.get && !useCupertinoUi) return content;
      // 旧 GetX 控件继续从同一导航树读取 SDK 主题和消息宿主。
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
        final pages = [
          for (final route in routes.entries)
            GetPage(
              name: route.key,
              page: () => route.value(context),
            ),
        ];
        if (useCupertinoUi) {
          return GetCupertinoApp(
            title: title,
            debugShowCheckedModeBanner: false,
            navigatorObservers: observers,
            locale: settings.locale,
            supportedLocales: jobsDemoLocales,
            localizationsDelegates: jobsDemoLocalizationDelegates,
            theme: legacy.MaterialBasedCupertinoThemeData(
              materialTheme: brightness == Brightness.dark
                  ? darkLegacy
                  : lightLegacy,
            ),
            builder: buildContent,
            getPages: pages,
            home: home,
          ).ui;
        }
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
          getPages: pages,
          home: home,
        ).ui;
    }
  }
}

class DemoSplash extends StatefulWidget {
  const DemoSplash({
    super.key,
    required this.next,
    this.host = JobsAppHost.get,
    this.duration = AppConfig.splashDuration,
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
      widget.host.page(
        (_) => widget.next(),
        name: widget.destinationName,
      ),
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
                  SizedBox(
                    height: demoScale.height(8),
                  ),
                  Text(
                    'Flutter',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(
                    height: demoScale.height(24),
                  ),
                  Text(
                    tr(context, '功能实验室'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(
                    height: demoScale.height(40),
                  ),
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
    appBar: AppBar(
      title: Text(tr(context, '开屏演示')),
    ),
    body: Center(
      child: FilledButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tr(context, '开始探索')),
      ),
    ),
  );
}
