import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察 Center 如何将子控件居中，以及宽高因子如何影响自身占用空间。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@居中布局/Center.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '居中布局',
);

const demoDescription = '观察 Center 如何将子控件居中，以及宽高因子如何影响自身占用空间。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    CenterDemo(),
    title: 'Center 属性演示',
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CenterDemo();
  }
}

class CenterDemo extends StatelessWidget {
  const CenterDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surfaceContainerHighest,
      child: Center(
        widthFactor: 2.0, // 宽度为 child 的 2 倍
        heightFactor: 3.0, // 高度为 child 的 3 倍
        child: Container(
          color: colors.primary,
          width: demoScale.width(80),
          height: demoScale.height(80),
          child: Center(
            child: LegacyText(
              '居中',
              style: AppTextStyles.colored(
                color: colors.onPrimary,
              ),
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
      title: const LegacyText('居中布局'),
    ),
    body: SafeArea(
      child: const CenterDemo(),
    ),
  ),
);
