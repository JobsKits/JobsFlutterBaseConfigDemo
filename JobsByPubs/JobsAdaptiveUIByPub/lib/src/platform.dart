import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：根据 Flutter 目标平台决定启用哪套 UI 风格。

final _uiPlatformKey = Object();

// 真机和模拟器使用 Flutter 报告的平台，网页默认保留调用方的原始写法。
TargetPlatform? get _uiPlatform =>
    Zone.current[_uiPlatformKey] as TargetPlatform? ??
    (kIsWeb ? null : defaultTargetPlatform);

bool get useCupertinoUi => _uiPlatform == TargetPlatform.iOS;

// 鸿蒙版 Flutter 可能扩展平台枚举，标准 SDK 不直接引用其专有成员。
bool get useMaterialUi =>
    const {'android', 'ohos', 'harmonyos'}.contains(_uiPlatform?.name);

/// 仅让 [build] 中调用的 .ui 使用指定风格，不改设备平台和应用导航器。
/// Flutter 之后独立调用的 build 或点击回调需要分别传入要预览的风格。
T withJobsUiPlatform<T>(TargetPlatform platform, T Function() build) {
  if (_uiPlatform == platform) return build();
  return runZoned(
    build,
    zoneValues: {
      _uiPlatformKey: platform,
    },
  );
}

// Navigator 会在后续帧构建弹窗，让弹窗内容和弹出动画使用同一套风格。
WidgetBuilder bindJobsUiBuilder(WidgetBuilder builder) {
  final platform = Zone.current[_uiPlatformKey] as TargetPlatform?;
  if (platform == null) return builder;
  return (context) => withJobsUiPlatform(platform, () => builder(context));
}

Widget provideMaterialUiLocalizations(BuildContext context, Widget child) {
  // Localizations.of 从 context 向上读取翻译。Cupertino 容器里的旧 Material
  // 控件仍需要自己的翻译，比如按钮的默认文字。已有翻译时沿用它。
  if (Localizations.of<material.MaterialLocalizations>(
        context,
        material.MaterialLocalizations,
      ) !=
      null) {
    return child;
  }
  return Localizations.override(
    context: context,
    delegates: const [
      material.GlobalMaterialLocalizations.delegate,
      material.DefaultMaterialLocalizations.delegate,
    ],
    child: child,
  );
}
