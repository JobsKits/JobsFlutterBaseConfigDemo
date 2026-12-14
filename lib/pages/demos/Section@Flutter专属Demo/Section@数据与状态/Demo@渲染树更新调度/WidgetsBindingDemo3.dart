import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察布局与绘制更新如何调度到渲染帧。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@渲染树更新调度/WidgetsBindingDemo3.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '渲染树更新调度',
);

const demoDescription = '观察布局与绘制更新如何调度到渲染帧。';

void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        home: Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('Render Tree Update'),
          ),
          body: const RenderUpdateDemo(),
        ),
      ),
    );
  }
}

class RenderUpdateDemo extends StatefulWidget {
  const RenderUpdateDemo({super.key});

  @override
  State<RenderUpdateDemo> createState() => _RenderUpdateDemoState();
}

class _RenderUpdateDemoState extends State<RenderUpdateDemo> {
  String _message = "Initial State";

  void _updateUI() {
    setState(() {
      _message = "UI Updated!";
    });
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LegacyText(
            _message,
            style: AppTextStyles.sized(
              fontSize: demoScale.font(24),
            ),
          ),
          ElevatedButton(
            onPressed: _updateUI,
            child: const LegacyText('Update UI'),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'WidgetsBindingDemo3',
);
