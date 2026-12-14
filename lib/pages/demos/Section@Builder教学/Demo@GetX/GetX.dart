import 'package:get/get.dart' as getx;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：从 GetX 回调取得控制器，读取其中的 Rx 值。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@GetX/GetX.dart'

const title = 'GetX';
const description = '从 GetX 回调取得控制器，读取其中的 Rx 值。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ReactiveGetBuilderDemo(),
  ),
);

class _Counter extends getx.GetxController {
  final count = getx.RxInt(0);

  @override
  void onClose() {
    count.close();
    super.onClose();
  }
}

class ReactiveGetBuilderDemo extends StatefulWidget {
  const ReactiveGetBuilderDemo({super.key});

  @override
  State<ReactiveGetBuilderDemo> createState() => _ReactiveGetBuilderDemoState();
}

class _ReactiveGetBuilderDemoState extends State<ReactiveGetBuilderDemo> {
  final _controller = _Counter();

  @override
  void dispose() {
    // 子组件先撤销对 Rx 的订阅，页面再关闭控制器。
    _controller.onDelete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: getx.GetX<_Counter>(
      init: _controller,
      global: false,
      // GetX 记录回调读取的 Rx 值。修改 count.value 即可更新。
      builder: (controller) => BuilderDemoControls(
        children: [
          Text('计数：${controller.count.value}'),
          FilledButton(
            onPressed: () => controller.count.value++,
            child: const Text('加一'),
          ),
        ],
      ),
    ),
  );
}
