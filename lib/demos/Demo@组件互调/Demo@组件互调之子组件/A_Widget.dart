// 独立运行：flutter run -t "lib/demos/Demo@组件互调/Demo@组件互调之子组件/A_Widget.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';

const demoDescription =
    '通过子组件回调通知父组件，观察父级界面更新。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '组件互调之子组件');

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    A_Widget(),
    title: 'Betting Casino My Bet List View',
  ),
);

// ignore: camel_case_types
class A_Widget extends StatelessWidget {
  const A_Widget({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(child: buildTextWidget());
  }

  Widget buildTextWidget() {
    return LegacyText(
      'Hello from A_Widget!',
      style: TextStyle(fontSize: 20.dsp, color: Colors.blue),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'A_Widget');
