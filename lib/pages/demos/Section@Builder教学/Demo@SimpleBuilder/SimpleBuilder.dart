import 'package:get/get.dart' show SimpleBuilder, Value;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：体验 GetX 接收 BuildContext 的低层构建入口。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@SimpleBuilder/SimpleBuilder.dart'

const title = 'SimpleBuilder';
const description = '体验 GetX 接收 BuildContext 的低层构建入口。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: SimpleGetBuilderDemo(),
  ),
);

class SimpleGetBuilderDemo extends StatefulWidget {
  const SimpleGetBuilderDemo({super.key});

  @override
  State<SimpleGetBuilderDemo> createState() => _SimpleGetBuilderDemoState();
}

class _SimpleGetBuilderDemoState extends State<SimpleGetBuilderDemo> {
  final _count = Value<int>(0);

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: SimpleBuilder(
      // 传入的是 BuildContext。GetX 的 Value 在这里读出，SimpleBuilder 会自动收集它的监听。
      builder: (context) => BuilderDemoControls(
        children: [
          Text('计数：${_count.value}'),
          FilledButton(
            onPressed: () => _count.value = (_count.value ?? 0) + 1,
            child: const Text('加一'),
          ),
        ],
      ),
    ),
  );
}
