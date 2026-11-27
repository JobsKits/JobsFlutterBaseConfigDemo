// 独立运行：flutter run -t "lib/demos/Demo@SafeArea安全区/safe_area_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

const safeAreaDescription =
    '让彩色内容避开系统遮挡区域，并为四边分别提供最小间距。在桌面可看到自定义留白，在带安全区的设备上可观察系统边距。';

void main() =>
    runApp(const JobsDemoApp(title: 'SafeArea', home: SafeAreaTeachingDemo()));

class SafeAreaTeachingDemo extends StatelessWidget {
  const SafeAreaTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('SafeArea'),
        description: safeAreaDescription,
      ),
      body: SafeArea(
        key: const ValueKey('safe-area-example'), // 组件身份。
        left: true, // 避开设备左侧的系统遮挡。
        top: true, // 避开顶部刘海和状态栏占用区域。
        right: true, // 避开设备右侧的系统遮挡。
        bottom: true, // 避开底部手势区。
        minimum: EdgeInsets.all(scale.radius(16)), // 每条边至少留出这个距离。
        maintainBottomViewPadding: true, // 键盘弹出时保留原始底部安全距离。
        child: ColoredBox(color: colors.primaryContainer), // 需要留在安全区内的内容。
      ),
    );
  }
}
