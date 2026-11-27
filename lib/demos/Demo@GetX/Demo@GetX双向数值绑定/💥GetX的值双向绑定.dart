// 独立运行：flutter run -t "lib/demos/Demo@GetX/Demo@GetX双向数值绑定/💥GetX的值双向绑定.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX双向数值绑定/jobs_binding.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX双向数值绑定/jobs_page.dart';
import 'package:flutter/widgets.dart';

const demoDescription =
    '修改双向绑定的数值，观察 GetX 状态和输入显示同步变化。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: 'GetX双向数值绑定');

void legacyOriginalMain() {
  legacyCaptureApp(
    LegacyAppBoundary(
      app: GetMaterialApp(
        title: '💥GetX的值双向绑定',
        initialRoute: '/jobs',
        getPages: [
          GetPage(
            name: '/jobs',
            page: () => const JobsPage(),
            binding: JobsBinding(),
          ),
        ],
      ),
    ),
  );
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'GetX的值双向绑定');
