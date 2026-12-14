import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/platform_support.dart';
import '../../../demo_hub/platform_strings.dart';

// 作用：修改并发送共享数据，再请求刷新桌面小组件，观察应用与小组件之间的数据同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@桌面小组件/桌面小组件.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: platformWidgetDescription,
    home: WidgetDataLabDemo(),
  ),
);

const platformWidgetDescription = '修改并发送共享数据，再请求刷新桌面小组件，观察应用与小组件之间的数据同步。';

class WidgetDataLabDemo extends StatefulWidget {
  const WidgetDataLabDemo({super.key});
  @override
  State<WidgetDataLabDemo> createState() => _WidgetDataLabDemoState();
}

class _WidgetDataLabDemoState extends State<WidgetDataLabDemo> {
  final state = NativeLabState();
  final text = TextEditingController(
    text: 'Jobs Flutter',
  );
  @override
  void dispose() {
    state.dispose();
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NativeLabPanel(
    title: '小组件共享数据',
    state: state,
    children: [
      TextField(
        controller: text,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: platformText(context, '内容'),
        ),
      ),
      nativeButton(
        context,
        state,
        '更新小组件',
        'widget.write',
        {
          'text': text.text,
        },
      ),
      nativeButton(
        context,
        state,
        '读取',
        'widget.read',
      ),
    ],
  );
}
