import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在第二个页面读写 GetX 响应式值，观察跨页展示更新。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX页面状态示例二/GetX_PageStateDemo2.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'GetX页面状态示例二',
);

const demoDescription = '在第二个页面读写 GetX 响应式值，观察跨页展示更新。';

// 公共测试器路径

// https://github.com/jonataslaw/getx
// 这个类给我们演示了如何使用 GetX 来管理状态，并自动更新 UI。
void legacyOriginalMain() {
  final Legacy46CounterController counterController = Get.put(
    Legacy46CounterController(),
  );
  legacyCaptureApp(
    JobsMaterialRunner.builder(
      title: 'GetX Demo',
      builder: (ctx) {
        return Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('GetX Demo'),
          ),
          body: Center(
            // 使用 Obx 来获取状态并自动更新 UI
            child: Obx(
              () => LegacyText(
                'Count: ${counterController.count.value}',
                style: AppTextStyles.sized(
                  fontSize: 24.dsp,
                ),
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              // 调用控制器的增加计数器方法
              counterController.increment();
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    ),
  );
}

class Legacy46CounterController extends GetxController {
  var count = 0.obs; // 使用 RxInt 包装计数器变量
  void increment() {
    count++; // 自动触发 UI 更新
  }
}

typedef CounterController = Legacy46CounterController;

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'GetX_PageStateDemo2',
  onDispose: () {
    if (Get.isRegistered<CounterController>()) Get.delete<CounterController>();
  },
);
