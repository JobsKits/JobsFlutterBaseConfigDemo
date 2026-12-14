import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用双指缩放，观察比例变化如何转化为内容大小。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@缩放手势/ScaleDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '缩放手势',
);

const demoDescription = '用双指缩放，观察比例变化如何转化为内容大小。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ScaleDemo(),
    title: 'Scale Gesture Demo',
  ),
);

class ScaleDemo extends StatelessWidget {
  const ScaleDemo({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: ScaleWidget(),
    );
  }
}

class ScaleWidget extends StatefulWidget {
  const ScaleWidget({super.key});
  @override
  State<ScaleWidget> createState() => _ScaleWidgetState();
}

class _ScaleWidgetState extends State<ScaleWidget> {
  double _scale = 1.0;
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
    return GestureDetector(
      onScaleStart: (details) {
        legacyDebugPrint('Scale start');
      },
      onScaleUpdate: (details) {
        setState(() {
          _scale = details.scale;
        });
        legacyDebugPrint('Scale update: ${details.scale}');
      },
      onScaleEnd: (details) {
        legacyDebugPrint('Scale end');
      },
      child: Transform.scale(
        scale: _scale,
        child: Container(
          color: Colors.red,
          width: demoScale.width(100),
          height: demoScale.height(100),
          child: const Center(
            child: LegacyText(
              'Scale Me',
              style: AppTextStyles.white,
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('缩放手势'),
    ),
    body: SafeArea(
      child: const ScaleDemo(),
    ),
  ),
);
