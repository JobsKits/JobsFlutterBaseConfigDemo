import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

export 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoColors, jobsDemoSystemOverlayStyle, jobsDemoTheme;

// 作用：生成白天与黑夜主题并根据用户设置解析实际明暗模式。

abstract final class AppTheme {
  static ThemeData light({JobsDemoScale? scale}) =>
      _build(Brightness.light, scale);

  static ThemeData dark({JobsDemoScale? scale}) =>
      _build(Brightness.dark, scale);

  static Brightness brightness(ThemeMode mode, Brightness platformBrightness) =>
      switch (mode) {
        ThemeMode.system => platformBrightness,
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
      };

  static ThemeData _build(Brightness brightness, JobsDemoScale? scale) {
    final theme = jobsDemoTheme(
      brightness,
      scale: scale,
    );
    return theme.copyWith(
      extensions: [
        ...theme.extensions.values,
        AppColors.forBrightness(brightness),
      ],
    );
  }
}
