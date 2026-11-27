// 独立运行：flutter run -t "lib/demos/Demo@安全区页面封装用法/JobsSafeArea_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/utils/JobsSafeArea.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription =
    '演示 JobsSafeArea 如何为页面内容和底栏应用系统安全区，输入框弹出键盘时由 Scaffold 调整可用空间。';

void main() => runApp(
  const JobsDemoApp(title: 'JobsSafeArea', home: JobsSafeAreaTeachingDemo()),
);

class JobsSafeAreaTeachingDemo extends StatelessWidget {
  const JobsSafeAreaTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return JobsSafeArea(
      key: const ValueKey('safe-page'), // 标识安全区页面实例。
      appBar: JobsDemoAppBar(
        title: const Text('JobsSafeArea'),
        description: demoDescription,
      ), // 页面导航栏，由 Scaffold 单独处理顶部安全区。
      body: Center(
        child: SizedBox(
          width: scale.width(240),
          child: TextField(
            decoration: InputDecoration(
              labelText: 'Local note',
              border: const OutlineInputBorder(),
              labelStyle: TextStyle(fontSize: scale.font(14)),
            ),
            style: TextStyle(fontSize: scale.font(16)),
            textAlign: TextAlign.center,
          ),
        ),
      ), // 放在系统安全区内的页面正文。
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(scale.width(12)),
        child: Text(
          'Footer',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: scale.font(14)),
        ),
      ), // 自带底部安全区的底栏内容。
      floatingActionButton: null, // 可选悬浮操作按钮。
      backgroundColor: colors.surface, // 跟随主题的页面背景。
      resizeToAvoidBottomInset: true, // 键盘出现时缩减页面正文可用高度。
    );
  }
}
