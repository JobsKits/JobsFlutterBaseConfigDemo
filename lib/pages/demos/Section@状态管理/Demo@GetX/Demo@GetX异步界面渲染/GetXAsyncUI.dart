import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：触发 GetX 异步状态更新，观察加载和完成时的界面。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX异步界面渲染/GetXAsyncUI.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'GetX异步界面渲染',
);

const demoDescription = '触发 GetX 异步状态更新，观察加载和完成时的界面。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    A(),
    title: 'XXX',
  ),
);

class A extends GetView<Legacy144ACtrl> {
  const A({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Legacy144ACtrl>(
      init: Legacy144ACtrl(),
      id: "register",
      builder: (_) {
        controller.context = context;
        return Scaffold(
          body: _buildView(context),
        );
      },
    );
  }

  Widget _buildView(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () {
              controller.startTimer();
            },
            child: const LegacyText("Start Timer"),
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          Obx(
            () => LegacyText(
              controller.isUpdated.value
                  ? "Content updated after 1 seconds"
                  : "Press the button to start timer",
              style: AppTextStyles.sized(
                fontSize: demoScale.font(24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Legacy144ACtrl extends GetxController {
  BuildContext? context;
  var isUpdated = false.obs;

  void startTimer() {
    Future.delayed(
      const Duration(
        seconds: 1,
      ),
      () {
        isUpdated.value = true;
        update(["register"]);
      },
    );
  }
}

typedef ACtrl = Legacy144ACtrl;

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'GetXAsyncUI',
  onDispose: () {
    if (Get.isRegistered<ACtrl>()) Get.delete<ACtrl>();
  },
);
