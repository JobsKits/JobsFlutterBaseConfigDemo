import 'package:flutter/painting.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:material_ui/material_ui.dart' show Colors;

// 作用：集中构建文字样式并提供常用字重、色彩和字体。字号由使用方按当前布局比例传入。

abstract final class AppTextStyles {
  static const inherited = TextStyle();
  static const bold = TextStyle(
    fontWeight: FontWeight.bold,
  );
  static const semibold = TextStyle(
    fontWeight: FontWeight.w600,
  );
  static const italic = TextStyle(
    fontStyle: FontStyle.italic,
  );
  static const struckThrough = TextStyle(
    decoration: TextDecoration.lineThrough,
  );

  static const white = TextStyle(
    color: Colors.white,
  );
  static const black = TextStyle(
    color: Colors.black,
  );
  static const red = TextStyle(
    color: Colors.red,
  );
  static const whiteBold = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
  );
  static const redBold = TextStyle(
    color: Colors.red,
    fontWeight: FontWeight.bold,
  );
  static const greenBold = TextStyle(
    color: Colors.green,
    fontWeight: FontWeight.bold,
  );
  static const blueBold = TextStyle(
    color: Colors.blue,
    fontWeight: FontWeight.bold,
  );
  static const blueUnderlined = TextStyle(
    color: Colors.blue,
    decoration: TextDecoration.underline,
  );

  static const helveticaNeue = TextStyle(
    fontFamily: 'Helvetica Neue',
  );
  static const monospace = TextStyle(
    fontFamily: 'monospace',
  );
  static const akrobatBold = TextStyle(
    fontFamily: 'Akrobat-Bold',
  );
  static const proximaNovaBold = TextStyle(
    fontFamily: 'Proximanova-bold',
  );

  static TextStyle floatingClockLabel(JobsDemoScale scale) {
    return TextStyle(
      fontSize: scale.font(16),
      fontWeight: FontWeight.normal,
    );
  }

  static TextStyle floatingClockHint(JobsDemoScale scale) {
    return white.copyWith(
      fontSize: scale.font(17),
    );
  }

  static TextStyle floatingClockValue(JobsDemoScale scale) {
    return white.copyWith(
      fontSize: scale.font(18),
    );
  }

  static TextStyle homeHeading(JobsDemoScale scale) {
    return bold.copyWith(
      fontSize: scale.font(24),
    );
  }

  static TextStyle sized({double? fontSize}) {
    return TextStyle(
      fontSize: fontSize,
    );
  }

  static TextStyle colored({Color? color}) {
    return TextStyle(
      color: color,
    );
  }

  /// 为需要同时指定颜色、字号与装饰的文本配置统一入口。
  static TextStyle text({
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? height,
    Paint? foreground,
    List<FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  }) {
    return TextStyle(
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      height: height,
      foreground: foreground,
      fontFeatures: fontFeatures,
      decoration: decoration,
      decorationColor: decorationColor,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
    );
  }
}
