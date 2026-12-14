import 'package:flutter/widgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/platform_support.dart';

// 作用：打开新窗口并查看会话列表，观察同一应用下多个系统窗口的生命周期。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@多窗口会话/多窗口会话.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: platformScenesDescription,
    home: MultipleSceneLabDemo(),
  ),
);

const platformScenesDescription = '打开新窗口并查看会话列表，观察同一应用下多个系统窗口的生命周期。';

class MultipleSceneLabDemo extends StatefulWidget {
  const MultipleSceneLabDemo({super.key});
  @override
  State<MultipleSceneLabDemo> createState() => _MultipleSceneLabDemoState();
}

class _MultipleSceneLabDemoState extends State<MultipleSceneLabDemo> {
  final state = NativeLabState('scenes');
  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NativeLabPanel(
    title: '多窗口会话',
    state: state,
    children: [
      nativeButton(
        context,
        state,
        '重新加载',
        'scenes.list',
      ),
      nativeButton(
        context,
        state,
        '新建窗口',
        'scenes.open',
        {
          'title': 'Jobs Flutter',
        },
      ),
    ],
  );
}
