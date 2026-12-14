import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在示例区域分别执行单击、双击和长按，比较不同手势回调。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@单击双击与长按/TapDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '单击双击与长按',
);

const demoDescription = '在示例区域分别执行单击、双击和长按，比较不同手势回调。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    TapDemo(),
    title: 'Tap Gesture Demo',
  ),
);

class TapDemo extends StatelessWidget {
  const TapDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
      child: GestureDetector(
        onTap: () {
          legacyDebugPrint('Single tap');
        },
        onDoubleTap: () {
          legacyDebugPrint('Double tap');
        },
        onLongPress: () {
          legacyDebugPrint('Long press');
        },
        child: Container(
          color: Colors.blue,
          width: demoScale.width(100),
          height: demoScale.height(100),
          child: const Center(
            child: LegacyText(
              'Tap Me',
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
      title: const LegacyText('单击双击与长按'),
    ),
    body: SafeArea(
      child: const TapDemo(),
    ),
  ),
);
