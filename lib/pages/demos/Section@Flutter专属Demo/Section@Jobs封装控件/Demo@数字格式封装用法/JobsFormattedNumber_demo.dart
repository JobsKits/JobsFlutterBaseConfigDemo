import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsFormattedNumber 为本地金额添加千位分组和前后缀，并用不同的字号显示整数与小数。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@数字格式封装用法/JobsFormattedNumber_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsFormattedNumber',
    home: JobsFormattedNumberTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsFormattedNumber 为本地金额添加千位分组和前后缀，并用不同的字号显示整数与小数。';

class JobsFormattedNumberTeachingDemo extends StatelessWidget {
  const JobsFormattedNumberTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsFormattedNumber'),
        description: demoDescription,
      ),
      body: Center(
        child: JobsFormattedNumber(
          key: const ValueKey('amount'), // 标识金额展示实例。
          value: 12345.68, // 待格式化的数值。
          decimals: 2, // 保留小数位数。
          grouping: true, // 插入千位分组符号。
          prefix: '¥', // 数值之前的文字。
          suffix: ' CNY', // 数值之后的文字。
          style: AppTextStyles.text(
            fontSize: scale.font(32),
            color: colors.onSurface,
          ), // 整数与通用样式。
          fractionStyle: AppTextStyles.text(
            fontSize: scale.font(20),
            color: colors.primary,
          ), // 小数部分单独覆盖的样式。
        ),
      ),
    );
  }
}
