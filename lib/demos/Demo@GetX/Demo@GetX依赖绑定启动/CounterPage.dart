import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX依赖绑定启动/CounterController.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

/// 页面
class CounterPage extends GetView<CounterController> {
  const CounterPage({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(title: const LegacyText('GetView 示例')),
      body: Center(
        child: Obx(
          () => LegacyText(
            '当前计数：${controller.count.value}',
            style: TextStyle(fontSize: demoScale.font(24)),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: controller.increment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
