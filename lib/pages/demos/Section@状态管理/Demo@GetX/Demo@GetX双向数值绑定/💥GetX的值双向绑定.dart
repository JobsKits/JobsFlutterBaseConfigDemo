import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX双向数值绑定/jobs_binding.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX双向数值绑定/jobs_page.dart';
import 'package:flutter/widgets.dart';

// 作用：修改双向绑定的数值，观察 GetX 状态和输入显示同步变化。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX双向数值绑定/💥GetX的值双向绑定.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'GetX双向数值绑定',
);

const demoDescription = '修改双向绑定的数值，观察 GetX 状态和输入显示同步变化。';

void legacyOriginalMain() {
  legacyCaptureApp(
    LegacyAppBoundary(
      app: GetMaterialApp(
        title: '💥GetX的值双向绑定',
        initialRoute: '/jobs',
        getPages: [
          // 用 name 给路由命名，用 page 配置页面构建函数。若接入 binding，进入路由时会注册依赖。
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

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'GetX的值双向绑定',
);
