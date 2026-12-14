import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

export '../values/app_config.dart';

// 作用：提供旧示例使用的文字样式、调试日志和 AppConfig 兼容入口。

TextStyle normalTextStyle({
  double fontSize = 16,
  Color color = Colors.blue,
  FontWeight fontWeight = FontWeight.normal,
}) => AppTextStyles.text(
  fontSize: fontSize,
  color: color,
  fontWeight: fontWeight,
  decoration: TextDecoration.none,
);

void debugLog(Object? message) {
  final trace = StackTrace.current.toString().split('\n')[1];
  final location = trace.contains('(')
      ? trace.substring(
          trace.indexOf('('),
          trace.indexOf(')') + 1,
        )
      : '';
  debugPrint('🧭 $location 👉 $message');
}
