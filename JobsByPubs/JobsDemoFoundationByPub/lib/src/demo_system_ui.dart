import 'package:flutter/services.dart';

// 作用：按亮暗主题设置状态栏及导航系统栏的样式。

/// 生成与当前主题配对的系统栏样式，Demo 可以调整 Android 的对比度保护。
SystemUiOverlayStyle jobsDemoSystemOverlayStyle(
  Brightness brightness, {
  bool statusBarContrastEnforced = false,
  bool navigationBarContrastEnforced = true,
}) {
  final isDark = brightness == Brightness.dark;
  final surface = isDark ? const Color(0xFF0F1115) : const Color(0xFFFFFFFF);
  final icons = isDark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: surface, // Android 状态栏底色。
    statusBarIconBrightness: icons, // Android 状态栏图标亮度。
    statusBarBrightness: brightness, // iOS 用于选择状态栏文字样式的背景亮度。
    // Android 10+ 透明状态栏的对比度保护。
    systemStatusBarContrastEnforced: statusBarContrastEnforced,
    systemNavigationBarColor: surface, // Android 导航栏底色。
    systemNavigationBarIconBrightness: icons, // Android 导航栏图标亮度。
    systemNavigationBarDividerColor: surface, // Android 导航栏分隔线颜色。
    // Android 10+ 透明导航栏的对比度保护。
    systemNavigationBarContrastEnforced: navigationBarContrastEnforced,
  );
}
