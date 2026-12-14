import 'package:flutter/painting.dart';
import 'app_colors.dart';
import 'app_radii.dart';

// 作用：集中生成可复用的圆角、描边和状态背景装饰。

/// 视觉装饰由样式层统一构建，业务页只传入所需语义。
abstract final class AppDecorations {
  static BoxDecoration status(
    AppStatusColors colors, {
    double radius = AppRadii.status,
  }) => BoxDecoration(
    color: colors.background,
    borderRadius: BorderRadius.circular(radius),
  );
}
