import 'dart:ui' show Size;

// 作用：提供应用名称、启动参数及编译时配置。

/// Dart 应用层的固定配置。App 名称可通过 --dart-define 覆盖。
abstract final class AppConfig {
  static const appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Jobs Flutter',
  );

  static const splashDuration = Duration(
    seconds: 2,
  );

  /// 供旧设计稿定位像素尺寸。页面布局使用 AppSizes.scaleOf。
  static const designSize = Size(1125, 2436);
}
