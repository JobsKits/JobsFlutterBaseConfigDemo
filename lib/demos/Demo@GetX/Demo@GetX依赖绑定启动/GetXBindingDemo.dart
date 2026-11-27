// 独立运行：flutter run -t "lib/demos/Demo@GetX/Demo@GetX依赖绑定启动/GetXBindingDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX依赖绑定启动/CounterPage.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX依赖绑定启动/CounterBinding.dart';
import 'package:flutter/widgets.dart';

const demoDescription =
    '用 GetX Binding 绑定页面依赖，观察控制器随路由进入的注入。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: 'GetX依赖绑定启动');

// 启动时注入 binding + view
void legacyOriginalMain() {
  legacyCaptureApp(
    LegacyAppBoundary(
      app: GetMaterialApp(
        initialBinding: CounterBinding(), // 注册依赖
        home: const CounterPage(), // 页面 UI
      ),
    ),
  );
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'GetXBindingDemo');
