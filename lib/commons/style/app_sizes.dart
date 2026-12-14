import 'package:flutter/widgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;

export 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;

// 作用：集中定义间距、标准尺寸和随窗口变化的缩放入口。

abstract final class AppSizes {
  static const double controlGap = 12;
  static const double pagePadding = 16;
  static const double sectionGap = 24;
  static const double minimumTapTarget = 48;
  static const double contentMaxWidth = 560;

  /// 根据当前 Widget 所在窗口的 MediaQuery 计算缩放，旋转或分屏时会重新读取。
  static JobsDemoScale scaleOf(BuildContext context) =>
      JobsDemoScale.of(context);
}
