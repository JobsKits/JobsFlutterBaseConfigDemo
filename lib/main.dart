import 'dart:async';
import 'dart:developer' as developer;

import 'package:dart_ping_ios/dart_ping_ios.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeMode;

import 'core/app_initializer.dart';
import 'core/engagelab_app_badge.dart';
import 'demo_hub/demo_hub_app.dart';
import 'demo_hub/world_clock.dart';
import 'demos/Demo@SQLite数据库读写/数据库初始化.dart';
import 'demos/Demo@原生与Flutter往返/独立引擎页面.dart';

/// 启动模板按执行顺序列出公共能力。派生项目可以按功能移除对应配置。
Future<void> main() async {
  // VS Code 的三个启动配置都运行本文件，只传入不同的 App 宿主名称。
  final host = JobsAppHost.fromName(
    const String.fromEnvironment('JOBS_APP_HOST', defaultValue: 'get'),
  );
  // runApp 会自动初始化 Flutter 绑定。这里会先读取本地偏好并设置系统栏，
  // 因此提前初始化绑定，供平台通道和 PlatformDispatcher 使用。
  final binding = WidgetsFlutterBinding.ensureInitialized();

  // 框架捕获的错误沿用 Flutter 报告器。根 isolate 未捕获的异步错误也交给
  // 同一报告器，true 表示已经处理报告，避免引擎再输出一遍。
  FlutterError.onError ??= FlutterError.presentError;
  binding.platformDispatcher.onError ??= (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'Jobs Flutter',
      ),
    );
    return true;
  };

  // 内部调用 initializeTimeZones()，启动时加载内置 IANA 数据供世界时钟使用。
  WorldClockCatalog.initialize();

  // iOS 没有命令行 ping，先注册插件提供的实现。实际探测由功能 Demo 触发。
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    DartPingIOS.register();
  }

  // SharedPreferences 缓存键值设置，兼容旧 SpUtil 与主题、语言偏好。
  final settings = await AppInitializer.init();

  // 加载 Demo 词条和 Intl 日期数据。App 使用恢复出的语言与本地化代理。
  registerDemoHubTranslations();
  await initializeDateFormatting();

  // SQLite 有独立的数据文件和表结构，初始化完成后归还连接。
  await _prepareSqliteDemo();

  // 先把恢复后的有效主题同步到系统栏，路由随后用同一份样式响应主题。
  final brightness = switch (settings.themeMode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => binding.platformDispatcher.platformBrightness,
  };
  SystemChrome.setSystemUIOverlayStyle(jobsDemoSystemOverlayStyle(brightness));

  // 空列表由系统与宿主决定方向。等方向请求完成，再挂载唯一的 JobsApp。
  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[])
      .then((_) {
        runApp(JobsApp(settings: settings, host: host));
        // 清理的是系统桌面图标的通知数字。平台差异集中在 Engagelab 封装中。
        unawaited(resetEngagelabAppBadge());
      });
}

/// 根部收口公共交互。所选宿主只改变 App 容器和导航结构。
class JobsApp extends StatelessWidget {
  const JobsApp({
    super.key,
    required this.settings,
    this.host = JobsAppHost.get,
  });

  final JobsDemoSettings settings;
  final JobsAppHost host;

  @override
  Widget build(BuildContext context) => GestureDetector(
    // 空白区域也处理点击，输入框、按钮和滚动手势继续由子控件优先处理。
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: DemoHubApp(
      settings: settings,
      host: host,
      builder: EasyLoading.init(builder: _configureLoadingOverlay),
      onLifecycleStateChanged: kDebugMode ? _logLifecycleState : null,
      onReturnToForeground: () => unawaited(resetEngagelabAppBadge()),
    ),
  );
}

Future<void> _prepareSqliteDemo() async {
  // 该 Demo 使用 sqflite 的 iOS、Android 宿主实现。
  if (kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.iOS &&
          defaultTargetPlatform != TargetPlatform.android)) {
    return;
  }
  try {
    await initializeSqliteDemoDatabase();
  } on Exception catch (error, stack) {
    // 数据库只服务 SQLite Demo，其他示例可以启动，打开该页时可重试。
    developer.log('初始化示例数据库失败', error: error, stackTrace: stack);
  }
}

Widget _configureLoadingOverlay(BuildContext context, Widget? overlay) {
  // 在有 MediaQuery 的根构建阶段读取当前窗口。横竖屏及分屏变化会重新计算，
  // 长宽各用同一比例因子，字体还保留系统辅助字号缩放。
  final scale = JobsDemoScale.of(context);
  final colors = Theme.of(context).colorScheme;
  EasyLoading.instance
    // 提示样式及图标，custom 使用下面配置的主题色。
    ..loadingStyle = EasyLoadingStyle.custom
    // 不确定进度时显示淡入淡出的转圈。
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    // 默认不盖暗色遮罩。
    ..maskType = EasyLoadingMaskType.none
    // 纯文字提示的位置。
    ..toastPosition = EasyLoadingToastPosition.center
    // 提示淡入淡出。
    ..animationStyle = EasyLoadingAnimationStyle.opacity
    // 状态文字在提示内居中。
    ..textAlign = TextAlign.center
    // 提示框内边距。
    ..contentPadding = EdgeInsets.symmetric(
      horizontal: scale.width(20),
      vertical: scale.height(15),
    )
    // 状态文字下方的留白。
    ..textPadding = EdgeInsets.only(bottom: scale.height(10))
    // 指示器的宽高。
    ..indicatorSize = scale.radius(40)
    // 提示框圆角。
    ..radius = scale.radius(12)
    // 状态文字字号。
    ..fontSize = scale.font(15)
    // 百分比进度圈的描边宽度。
    ..progressWidth = scale.width(3)
    // ring、dualRing 指示器的描边宽度。
    ..lineWidth = scale.width(4)
    // 成功、失败、信息和纯文字提示自动关闭的时长。
    ..displayDuration = const Duration(seconds: 2)
    // 入场和退出的动画时长。
    ..animationDuration = const Duration(milliseconds: 200)
    // 自定义动画模式才需要传入动画实现。
    ..customAnimation = null
    // null 让库根据 textColor 和 fontSize 生成文字样式。
    ..textStyle = null
    // 与提示底色配对的正文色。
    ..textColor = colors.onSurface
    // 加载图标的颜色。
    ..indicatorColor = colors.primary
    // showProgress 的进度颜色。
    ..progressColor = colors.primary
    // 提示框随明暗主题变化的底色。
    ..backgroundColor = colors.surfaceContainerHighest
    // 空列表表示不绘制投影。
    ..boxShadow = const <BoxShadow>[]
    // 单次调用选择 custom 遮罩时使用的颜色。
    ..maskColor = const Color(0x66000000)
    // null 由遮罩类型决定底层是否可交互。
    ..userInteractions = null
    // 允许点遮罩区域关闭。单次调用可以覆盖。
    ..dismissOnTap = true
    // null 使用 indicatorType 指定的内置指示器。
    ..indicatorWidget = null
    // null 使用默认的成功图标。
    ..successWidget = null
    // null 使用默认的失败图标。
    ..errorWidget = null
    // null 使用默认的信息图标。
    ..infoWidget = null;
  return overlay ?? const SizedBox.shrink();
}

void _logLifecycleState(AppLifecycleState state) =>
    debugPrint('Jobs Flutter 生命周期：${state.name}');

/// 原生宿主启动的第二个 FlutterEngine，保留独立入口避免 release 树摇移除。
@pragma('vm:entry-point')
Future<void> jobsNativeBridgeEntry() => launchNativeBridgeEntry();
