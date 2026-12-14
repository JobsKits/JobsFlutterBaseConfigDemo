import 'package:get/get.dart' show GetxController, MixinBuilder, RxInt;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：在同一块界面同时读取普通字段和 Rx 值。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@MixinBuilder/MixinBuilder.dart'

const title = 'MixinBuilder';
const description = '在同一块界面同时读取普通字段和 Rx 值。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: MixedGetBuilderDemo(),
  ),
);

class _Counter extends GetxController {
  int plain = 0;
  final reactive = RxInt(0);

  void incrementPlain() {
    plain++;
    update();
  }

  @override
  void onClose() {
    reactive.close();
    super.onClose();
  }
}

class MixedGetBuilderDemo extends StatefulWidget {
  const MixedGetBuilderDemo({super.key});

  @override
  State<MixedGetBuilderDemo> createState() => _MixedGetBuilderDemoState();
}

class _MixedGetBuilderDemoState extends State<MixedGetBuilderDemo> {
  final _controller = _Counter();

  @override
  void dispose() {
    // global 为 false 时由本页持有控制器，退出时关闭它的 Rx。
    _controller.onDelete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: MixinBuilder<_Counter>(
      init: _controller,
      global: false,
      // 普通字段通过 update 通知，Rx 值通过本次回调的读取建立监听。
      builder: (controller) => BuilderDemoControls(
        children: [
          Text('普通值：${controller.plain}'),
          Text('响应值：${controller.reactive.value}'),
          Wrap(
            spacing: JobsDemoScale.of(context).width(8),
            children: [
              FilledButton(
                onPressed: controller.incrementPlain,
                child: const Text('普通值加一'),
              ),
              OutlinedButton(
                onPressed: () => controller.reactive.value++,
                child: const Text('响应值加一'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
