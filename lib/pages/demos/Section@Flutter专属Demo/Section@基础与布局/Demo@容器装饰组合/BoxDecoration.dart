import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：观察 Container 组合约束、填充与装饰时的显示效果。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@容器装饰组合/BoxDecoration.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '容器装饰组合',
);

const demoDescription = '观察 Container 组合约束、填充与装饰时的显示效果。';

// 公共测试器路径

// BoxDecoration 是最常见的装饰类，它可以用来设置背景颜色、背景图像、边框、阴影、渐变等
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyApp(),
    title: 'BoxDecoration Demo',
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        home: Container(
          width: demoScale.width(200),
          height: demoScale.height(200),
          decoration: DemoDecorations.elevated(
color: Colors.blue,
radius: demoScale.radius(10),
blurRadius: demoScale.radius(10),
offset: Offset(demoScale.width(2), demoScale.height(2)),
),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'BoxDecoration',
);
