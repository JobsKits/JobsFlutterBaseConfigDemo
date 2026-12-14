import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：根据 Flutter 目标平台决定启用哪套 UI 风格。

// defaultTargetPlatform 是 Flutter 用来选择控件行为的平台值。
// Android 模拟器和 iOS 模拟器会各自报告系统，Widget 测试也能替换这个值。
// kIsWeb 在编译成网页时为 true，网页沿用调用方原有的界面风格。
bool get useCupertinoUi =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

bool get useMaterialUi =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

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
