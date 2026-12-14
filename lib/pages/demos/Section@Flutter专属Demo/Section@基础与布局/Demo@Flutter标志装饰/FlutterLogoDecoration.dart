import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：查看 FlutterLogo 的布局、样式和装饰配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@Flutter标志装饰/FlutterLogoDecoration.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'Flutter标志装饰',
);

const demoDescription = '查看 FlutterLogo 的布局、样式和装饰配置。';

// 公共测试器路径

// FlutterLogoDecoration 是一个特殊的装饰类，用于显示 Flutter 的 logo
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyApp(),
    title: 'FlutterLogoDecoration Demo',
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: DecoratedBox(
        decoration: FlutterLogoDecoration(),
        child: SizedBox(
          width: demoScale.width(200),
          height: demoScale.height(200),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'FlutterLogoDecoration',
);
