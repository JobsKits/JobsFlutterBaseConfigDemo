// 独立运行：flutter run -t "lib/demos/Demo@视图层级调整示例二/main.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@全局路由观察/Pages.dart';
import 'package:flutter/widgets.dart';

const demoDescription =
    '改变第二种示例的子视图层级，查看绘制顺序的变化。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '视图层级调整示例二');

// 从 PageA 导航到 PageB 使用 Get.to 方法。
// 从 PageB 导航到 PageC 使用 Get.to 方法。
// 在 PageC 中，通过点击按钮，使用 Get.off 方法将 PageB 置于顶层，并关闭当前页面 PageC。
// 这样，PageB 就被置于顶层，PageC 被移除。
void legacyOriginalMain() {
  legacyCaptureApp(
    LegacyAppBoundary(
      app: GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const PageA()),
          GetPage(name: '/pageB', page: () => const PageB()),
          GetPage(name: '/pageC', page: () => const PageC()),
        ],
      ),
    ),
  );
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: '调整View层级顺序·143');
