import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX双向数值绑定/jobs_controller.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：提供「GetX双向数值绑定」的 JobsPage 界面与交互。

class JobsPage extends GetView<JobsController> {
  const JobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final textCtrl1 = TextEditingController();
    final textCtrl2 = TextEditingController();

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const LegacyText('Jobs 双向绑定两个输入框'),
      ),
      body: Padding(
        padding: EdgeInsets.all(demoScale.radius(20)),
        child: Obx(() {
          // 更新 TextEditingController 的 text（防止无限循环）
          if (textCtrl1.text != controller.text.value) {
            textCtrl1.text = controller.text.value;
            textCtrl1.selection = TextSelection.fromPosition(
              TextPosition(
                offset: textCtrl1.text.length,
              ),
            );
          }

          if (textCtrl2.text != controller.text.value) {
            textCtrl2.text = controller.text.value;
            textCtrl2.selection = TextSelection.fromPosition(
              TextPosition(
                offset: textCtrl2.text.length,
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: textCtrl1,
                decoration: legacyInputDecoration(
                  context,
                  InputDecoration(
                    labelText: '输入框 1',
                  ),
                ),
                onChanged: (v) => controller.text.value = v,
              ),
              SizedBox(
                height: demoScale.height(20),
              ),
              TextField(
                controller: textCtrl2,
                decoration: legacyInputDecoration(
                  context,
                  InputDecoration(
                    labelText: '输入框 2',
                  ),
                ),
                onChanged: (v) => controller.text.value = v,
              ),
              SizedBox(
                height: demoScale.height(20),
              ),
              LegacyText('你输入的是：${controller.text.value}'),
            ],
          );
        }),
      ),
    );
  }
}
