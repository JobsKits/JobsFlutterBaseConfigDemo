// 独立运行：flutter run -t "lib/demos/Demo@GetX/Demo@跨页面状态监听/CrossPagesListenDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@跨页面状态监听/form_controller.dart';
import 'package:jobs_flutter_base_config/demos/Demo@按钮封装教学/JobsButton.dart';
import 'package:jobs_flutter_base_config/demos/Demo@输入框封装教学/JobsTextField.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

const demoDescription =
    '在不同页面修改共享值，观察另一页面的状态监听。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '跨页面状态监听');

// flutter的demo，界面上有2个输入框，一个按钮。要求输入框有值的情况下，按钮才能按。
// 按钮点击事件是发出手机震动
// 状态管理用getx
// 按钮和输入框要进行封装成2个不同的类

void legacyOriginalMain() {
  legacyCaptureApp(
    JobsGetRunner.builder(
      title: 'Obx 测试',
      builder: (ctx) => HomeScreen(),
      bindings: null,
    ),
  );
}

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final FormController formController = Get.put(FormController());

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(description: demoDescription, title: const LegacyText('Flutter GetX Demo')),
      body: Padding(
        padding: EdgeInsets.all(demoScale.radius(16.0)),
        child: Column(
          children: [
            JobsTextField(
              controller: formController.firstTextController,
              hintText: legacyControlLabel(context, 'Enter first value'),
            ),
            SizedBox(height: demoScale.height(10)),
            JobsTextField(
              controller: formController.secondTextController,
              hintText: legacyControlLabel(context, 'Enter second value'),
            ),
            SizedBox(height: demoScale.height(20)),
            JobsButton(
              onPressed: formController.onButtonPressed,
              isButtonEnabled: formController.isButtonEnabled,
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'CrossPagesListenDemo');
