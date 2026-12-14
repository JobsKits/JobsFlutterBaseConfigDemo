import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：切换分页标签，查看自定义下划线指示器如何跟随当前项。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@分页下划线指示器/UnderlineTabIndicator.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '分页下划线指示器',
);

const demoDescription = '切换分页标签，查看自定义下划线指示器如何跟随当前项。';

void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        home: DefaultTabController(
          length: 2, // 定义选项卡的数量
          child: Scaffold(
            appBar: JobsDemoAppBar(
              description: demoDescription,
              title: const LegacyText('UnderlineTabIndicator Demo'),
              bottom: TabBar(
                tabs: [
                  Tab(
                    text: legacyControlLabel(context, 'Tab 1'),
                  ),
                  Tab(
                    text: legacyControlLabel(context, 'Tab 2'),
                  ),
                ],
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(
                    width: demoScale.width(4.0),
                    color: Colors.white,
                  ),
                  insets: EdgeInsets.symmetric(
                    horizontal: demoScale.width(16.0),
                  ),
                ),
              ),
            ),
            body: const TabBarView(
              children: [
                Center(
                  child: LegacyText('Content of Tab 1'),
                ),
                Center(
                  child: LegacyText('Content of Tab 2'),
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
  title: 'UnderlineTabIndicator',
);
