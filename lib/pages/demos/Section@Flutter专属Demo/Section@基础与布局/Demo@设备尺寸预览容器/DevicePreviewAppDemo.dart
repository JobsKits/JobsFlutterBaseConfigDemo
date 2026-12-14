import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:device_preview/device_preview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：通过设备预览容器切换可用尺寸，观察页面适配表现。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@设备尺寸预览容器/DevicePreviewAppDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '设备尺寸预览容器',
);

const demoDescription = '通过设备预览容器切换可用尺寸，观察页面适配表现。';

void legacyOriginalMain() {
  legacyCaptureApp(
    DevicePreview(
      enabled: true,
      builder: (context) => const DevicePreviewAppDemo(),
    ),
  );
}

class DevicePreviewAppDemo extends StatelessWidget {
  const DevicePreviewAppDemo({super.key});
  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        home: Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('DevicePreview 示例'),
          ),
          body: const Center(
            child: LegacyText(
              '📱 DevicePreview 可模拟设备\n'
              '• 模拟不同机型、方向、语言\n'
              '• 用于开发期适配与测试',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'DevicePreviewAppDemo',
);
