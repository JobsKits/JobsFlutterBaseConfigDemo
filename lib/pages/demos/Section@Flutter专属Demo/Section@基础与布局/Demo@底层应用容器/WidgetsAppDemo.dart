import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

// 作用：查看 WidgetsApp 这一底层容器如何装配页面及应用级配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@底层应用容器/WidgetsAppDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '底层应用容器',
);

const demoDescription = '查看 WidgetsApp 这一底层容器如何装配页面及应用级配置。';

void legacyOriginalMain() => legacyCaptureApp(const WidgetsAppDemo());

class WidgetsAppDemo extends StatelessWidget {
  const WidgetsAppDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: JobsDemoColors.popupSurface(context),
      builder: (context, child) => const Center(
        child: LegacyText(
          '🧱 WidgetsApp 是最基础的容器\n'
          '• 没有主题、没有 Material 组件\n'
          '• 通常作为 MaterialApp 的底层实现',
          textAlign: TextAlign.center,
        ),
      ),
      onGenerateRoute: (settings) => PageRouteBuilder(
        pageBuilder: (
          _,
          __,
          ___,
        ) => const Placeholder(),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'WidgetsAppDemo',
);
