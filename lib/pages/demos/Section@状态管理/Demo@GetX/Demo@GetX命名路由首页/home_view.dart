import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX命名路由示例一/home_controller.dart';

// 作用：从 GetX 路由首页选择入口，观察命名页面如何打开。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX命名路由首页/home_view.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'GetX命名路由首页',
);

const demoDescription = '从 GetX 路由首页选择入口，观察命名页面如何打开。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    HomeView(),
    title: 'Home',
  ),
);

// 使用Obx来监听count的变化，并在按钮按下时调用 controller.increment() 方法
class HomeView extends StatelessWidget {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    late final HomeController controller;
    if (Get.isRegistered<HomeController>()) {
      controller = Get.find<HomeController>();
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Obx(
          () => LegacyText(
            'Button pressed ${controller.count} times',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        SizedBox(
          height: demoScale.height(20),
        ),
        ElevatedButton(
          onPressed: controller.increment,
          child: const LegacyText('Increment'),
        ),
      ],
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'GetX_RouteDemo1·126',
);
