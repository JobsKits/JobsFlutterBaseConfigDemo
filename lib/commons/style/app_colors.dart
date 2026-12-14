import 'package:material_ui/material_ui.dart';

// 作用：管理明暗两套语义色并通过 context 向页面提供当前配色。

/// 状态提示的文字和承载底色成对使用。
final class AppStatusColors {
  const AppStatusColors({
    required this.foreground,
    required this.background,
  });

  final Color foreground;
  final Color background;
}

/// Flutter 的 ThemeExtension 可以把工程专用颜色注册到 ThemeData 上。
/// 读取它的 Widget 会随主题变化重建，因此页面始终使用同一组语义名称。
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.error,
    required this.warning,
    required this.danger,
    required this.menuSurface,
    required this.menuShadow,
    required this.sectionAccent,
  });

  static const light = AppColors(
    success: AppStatusColors(
      foreground: Color(0xFF0D5B37),
      background: Color(0xFFE4F6EC),
    ),
    error: AppStatusColors(
      foreground: Color(0xFF9E202D),
      background: Color(0xFFFCEBEE),
    ),
    warning: AppStatusColors(
      foreground: Color(0xFF704700),
      background: Color(0xFFFFF1CD),
    ),
    danger: AppStatusColors(
      foreground: Color(0xFF7A2249),
      background: Color(0xFFFBE8F1),
    ),
    menuSurface: Color(0xFFE8EFEB),
    menuShadow: Colors.black38,
    sectionAccent: Color(0xFF007AFF),
  );

  static const dark = AppColors(
    success: AppStatusColors(
      foreground: Color(0xFF9AF0BD),
      background: Color(0xFF173D2B),
    ),
    error: AppStatusColors(
      foreground: Color(0xFFFFAFB4),
      background: Color(0xFF4C2029),
    ),
    warning: AppStatusColors(
      foreground: Color(0xFFFFDB81),
      background: Color(0xFF4B3712),
    ),
    danger: AppStatusColors(
      foreground: Color(0xFFF9A7D4),
      background: Color(0xFF45213A),
    ),
    menuSurface: Color(0xFF232C28),
    menuShadow: Colors.black54,
    sectionAccent: Color(0xFF63AEFF),
  );

  final AppStatusColors success;
  final AppStatusColors error;
  final AppStatusColors warning;
  final AppStatusColors danger;
  final Color menuSurface;
  final Color menuShadow;
  final Color sectionAccent;

  static AppColors forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  AppColors copyWith({
    AppStatusColors? success,
    AppStatusColors? error,
    AppStatusColors? warning,
    AppStatusColors? danger,
    Color? menuSurface,
    Color? menuShadow,
    Color? sectionAccent,
  }) => AppColors(
    success: success ?? this.success,
    error: error ?? this.error,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    menuSurface: menuSurface ?? this.menuSurface,
    menuShadow: menuShadow ?? this.menuShadow,
    sectionAccent: sectionAccent ?? this.sectionAccent,
  );

  @override
  // 同时切换文字与底色，避免过渡帧把前景和背景混合成相近明度。
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : other ?? this;
}

extension AppColorsContext on BuildContext {
  /// 读取当前主题。独立演示可从宿主主题的明暗获取同一套默认色板。
  AppColors get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        AppColors.forBrightness(theme.brightness);
  }
}
