import 'package:get/get.dart' show GetBuilder, GetxController;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：修改控制器的普通字段，再用 update 通知订阅者。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@GetBuilder/GetBuilder.dart'

const title = 'GetBuilder';
const description = '修改控制器的普通字段，再用 update 通知订阅者。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ManualGetBuilderDemo(),
  ),
);

class _Counter extends GetxController {
  int count = 0;

  void increment() {
    count++;
    // 更新同 id 的 GetBuilder。只有 count++ 时，界面不会收到通知。
    update(['counter']);
  }
}

class ManualGetBuilderDemo extends StatelessWidget {
  const ManualGetBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: GetBuilder<_Counter>(
      init: _Counter(),
      global: false,
      id: 'counter',
      dispose: (state) => state.controller?.onDelete(),
      // 回调拿到控制器，可以直接读字段和调用方法。
      builder: (controller) => BuilderDemoControls(
        children: [
          Text('计数：${controller.count}'),
          FilledButton(
            onPressed: controller.increment,
            child: const Text('加一'),
          ),
        ],
      ),
    ),
  );
}
