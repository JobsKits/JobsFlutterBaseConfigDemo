import 'package:flutter/widgets.dart';
import '../../../../demo_hub/legacy_support.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX依赖绑定启动/CounterController.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX依赖绑定启动/CounterPage.dart'
    as old;

// 作用：观察 GetX 控制器绑定如何提供页面依赖，并点击更新计数。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@控制器绑定与计数/控制器绑定与计数.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  LegacyGetDemoApp(
    description: demoDescription,
    title: '控制器绑定与计数',
    builder: buildLegacyDemo,
  ),
);

const demoDescription = '观察 GetX 控制器绑定如何提供页面依赖，并点击更新计数。';

Widget buildLegacyDemo(BuildContext context) =>
    LegacyControllerScope<CounterController>(
      create: CounterController.new,
      builder: (_) => const old.CounterPage(),
    );
