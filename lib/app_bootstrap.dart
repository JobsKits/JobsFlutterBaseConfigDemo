import 'dart:async';
import 'dart:developer' as developer;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:dart_ping_ios/dart_ping_ios.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoSettings, jobsDemoSystemOverlayStyle;
import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'commons/index.dart';
import 'pages/demo_hub/world_clock.dart';
import 'pages/demos/Section@数据库/Section@原生数据库/Demo@SQLite数据库读写/数据库初始化.dart';
import 'global.dart';
import 'pages/index.dart';

// 作用：管理启动、加载、失败重试及应用服务就绪后的页面切换。

/// 框架回调里的错误由 FlutterError 处理，未被捕获的异步错误进入 onError。
/// 使用 ??= 保留宿主已经安装的错误处理器。
void configureAppErrorReporting(WidgetsBinding binding) {
  FlutterError.onError ??= FlutterError.presentError;
  binding.platformDispatcher.onError ??= (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: AppConfig.appName,
      ),
    );
    return true;
  };
}

/// 先准备服务和偏好，再应用系统栏与方向配置，最后交给应用壳。
Future<JobsDemoSettings> initializeApplication() async {
  WorldClockCatalog.initialize();
  if (useCupertinoUi) {
    DartPingIOS.register();
  }
  final settings = await Global.init();
  try {
    registerDemoHubTranslations();
    await AppLocalizations.initializeDates();
    await _prepareSqliteDemo();

    final brightness = AppTheme.brightness(
      settings.themeMode,
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    // SystemChrome 通过平台通道配置系统栏。空方向列表交回给系统处理。
    SystemChrome.setSystemUIOverlayStyle(
      jobsDemoSystemOverlayStyle(brightness),
    );
    await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[]);
    unawaited(resetEngagelabAppBadge());
    return settings;
  } catch (_) {
    settings.dispose();
    rethrow;
  }
}

Future<void> _prepareSqliteDemo() async {
  if (kIsWeb || (!useCupertinoUi && !useMaterialUi)) return;
  try {
    await initializeSqliteDemoDatabase();
  } on Exception catch (error, stack) {
    // SQLite Demo 可以在打开页面时重新尝试。
    developer.log(
      '初始化示例数据库失败',
      error: error,
      stackTrace: stack,
    );
  }
}

/// 挂载启动界面并管理一次初始化的生命周期。
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    super.key,
    this.initialize = initializeApplication,
  });

  final Future<JobsDemoSettings> Function() initialize;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  JobsDemoSettings? _settings;
  bool _initializing = false;

  // initState 在这份 State 首次挂载时执行一次。重绘会再次调用 build，
  // 所以把异步初始化放在这里，避免每次重绘都重复读取偏好。
  @override
  void initState() {
    super.initState();
    AppLocalizations.registerStartupStrings();
    unawaited(_start());
  }

  Future<void> _start() async {
    if (_initializing) return;
    setState(() => _initializing = true);
    try {
      final settings = await widget.initialize();
      // await 期间页面可能已经卸载。mounted 为 false 时释放刚拿到的设置，
      // 避免在已经销毁的 State 上调用 setState。
      if (!mounted) {
        settings.dispose();
        return;
      }
      // setState 标记当前 Widget 需要重新 build，界面随后切换到 JobsApp。
      setState(() => _settings = settings);
    } catch (error, stack) {
      developer.log(
        '应用初始化失败',
        error: error,
        stackTrace: stack,
      );
      if (mounted) {
        setState(() => _initializing = false);
      }
    }
  }

  @override
  void dispose() {
    _settings?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_settings case final settings?) {
      return JobsApp(
        settings: settings,
      );
    }
    // 此时只需要主题和语言环境，应用路由由就绪后的 GetX 宿主创建。
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      supportedLocales: jobsDemoLocales,
      localizationsDelegates: jobsDemoLocalizationDelegates,
      // builder 拿到的 context 位于 App 提供的主题和语言环境里，
      // 因此启动页也能读取文字翻译及语义配色。
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(
                AppSizes.scaleOf(context).width(AppSizes.pagePadding),
              ),
              child: _initializing
                  ? Semantics(
                      key: const ValueKey('app-bootstrap-loading'),
                      label: tr(
                        context,
                        AppLocalizations.starting,
                      ),
                      child: useCupertinoUi
                          ? const CupertinoActivityIndicator()
                          : const CircularProgressIndicator(),
                    )
                  : _StartupError(
                      onRetry: _start,
                    ),
            ),
          ),
        ),
      ).ui,
    ).ui;
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final error = context.appColors.error;
    final scale = AppSizes.scaleOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: scale.width(AppSizes.contentMaxWidth),
      ),
      child: DecoratedBox(
        decoration: AppDecorations.status(
          error,
          radius: scale.radius(AppRadii.status),
        ),
        child: Padding(
          padding: EdgeInsets.all(scale.width(AppSizes.pagePadding)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: scale.height(AppSizes.controlGap),
            children: [
              Text(
                tr(
                  context,
                  AppLocalizations.startupFailed,
                ),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: error.foreground,
                ),
              ),
              FilledButton(
                key: const ValueKey('app-bootstrap-retry'),
                onPressed: onRetry,
                child: Text(tr(context, AppLocalizations.retry)),
              ).ui,
            ],
          ),
        ),
      ),
    );
  }
}
