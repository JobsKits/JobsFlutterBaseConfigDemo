import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：触发应用状态树重启，查看临时状态是否回到初始值。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@应用状态树重启/PhoenixAppDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '应用状态树重启',
);

const demoDescription = '触发应用状态树重启，查看临时状态是否回到初始值。';

void legacyOriginalMain() {
  legacyCaptureApp(
    Phoenix(
      child: const PhoenixAppDemo(),
    ),
  );
}

class PhoenixAppDemo extends StatelessWidget {
  const PhoenixAppDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        home: Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('Phoenix 示例'),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const LegacyText(
                  '🌀 Phoenix 提供全局热重启能力\n'
                  '• 调用 Phoenix.rebirth(context)\n'
                  '• 整个 App 状态树将重新启动',
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: demoScale.height(20),
                ),
                ElevatedButton(
                  onPressed: () => Phoenix.rebirth(context),
                  child: const LegacyText('重启 App'),
                ),
              ],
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
  title: 'PhoenixAppDemo',
);
