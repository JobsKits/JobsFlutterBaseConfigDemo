import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart' show JobsSmartSafeArea;
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsSmartSafeArea 只消费尚未处理的系统边距。最小内边距用于在安全区不足时留出内容间距。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@嵌套安全区封装用法/JobsSmartSafeArea_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsSmartSafeArea',
    home: JobsSmartSafeAreaTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsSmartSafeArea 只消费尚未处理的系统边距。最小内边距用于在安全区不足时留出内容间距。';

class JobsSmartSafeAreaTeachingDemo extends StatelessWidget {
  const JobsSmartSafeAreaTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsSmartSafeArea'),
        description: demoDescription,
      ),
      body: JobsSmartSafeArea(
        key: const ValueKey('safe-content'), // 标识安全区实例。
        top: false, // 此例顶部由外层导航栏处理。
        bottom: true, // 避开底部系统区域。
        left: true, // 避开左侧系统区域。
        right: true, // 避开右侧系统区域。
        minimum: EdgeInsets.all(scale.width(18)), // 每条边至少保留的内边距。
        maintainBottomViewPadding: false, // 键盘展开时不额外保留底部 viewPadding。
        child: ColoredBox(
          color: colors.surfaceContainer,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Text(
              'Safe area',
              style: AppTextStyles.sized(
                fontSize: scale.font(16),
              ),
            ),
          ),
        ), // 要放入安全区域的子控件。
      ),
    );
  }
}
