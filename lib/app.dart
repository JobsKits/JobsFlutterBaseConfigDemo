import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoSettings;
import 'package:material_ui/material_ui.dart' show Theme;
import 'commons/style/index.dart';
import 'commons/core/index.dart' show resetEngagelabAppBadge;
import 'pages/index.dart';

// 作用：组合主应用的 GetX 外壳、全局加载提示和键盘收起行为。

/// 根部收口公共交互，由 GetX 应用容器根据运行平台适配导航。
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
    // FocusManager 持有当前键盘焦点，unfocus 会让输入框失焦。
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: DemoHubApp(
      settings: settings,
      host: host,
      builder: EasyLoading.init(
        builder: _configureLoadingOverlay,
      ),
      onLifecycleStateChanged: kDebugMode ? _logLifecycleState : null,
      onReturnToForeground: () => unawaited(resetEngagelabAppBadge()),
    ),
  );
}

Widget _configureLoadingOverlay(BuildContext context, Widget? overlay) {
  // 在有 MediaQuery 的根构建阶段读取当前窗口。横竖屏及分屏变化会重新计算，
  // 长宽各用同一比例因子，字体还保留系统辅助字号缩放。
  final scale = AppSizes.scaleOf(context);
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
    ..textPadding = EdgeInsets.only(
      bottom: scale.height(10),
    )
    // 指示器的宽高。
    ..indicatorSize = scale.radius(40)
    // 提示框圆角。
    ..radius = scale.radius(AppRadii.status)
    // 状态文字字号。
    ..fontSize = scale.font(15)
    // 百分比进度圈的描边宽度。
    ..progressWidth = scale.width(3)
    // ring、dualRing 指示器的描边宽度。
    ..lineWidth = scale.width(4)
    // 成功、失败、信息和纯文字提示自动关闭的时长。
    ..displayDuration = const Duration(
      seconds: 2,
    )
    // 入场和退出的动画时长。
    ..animationDuration = const Duration(
      milliseconds: 200,
    )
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
