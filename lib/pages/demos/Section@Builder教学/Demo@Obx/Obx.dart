import 'package:get/get.dart' show Obx, RxInt;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：已有响应值时，用 Obx 在局部读取并显示。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@Obx/Obx.dart'

const title = 'Obx';
const description = '已有响应值时，用 Obx 在局部读取并显示。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: RxValueBuilderDemo(),
  ),
);

class RxValueBuilderDemo extends StatefulWidget {
  const RxValueBuilderDemo({super.key});

  @override
  State<RxValueBuilderDemo> createState() => _RxValueBuilderDemoState();
}

class _RxValueBuilderDemoState extends State<RxValueBuilderDemo> {
  final _count = RxInt(0);

  @override
  void dispose() {
    _count.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        // Obx 的回调没有参数。在闭包内读取 Rx，数据变化时只更新这一块。
        Obx(() => Text('计数：${_count.value}')),
        FilledButton(
          onPressed: () => _count.value++,
          child: const Text('加一'),
        ),
      ],
    ),
  );
}
