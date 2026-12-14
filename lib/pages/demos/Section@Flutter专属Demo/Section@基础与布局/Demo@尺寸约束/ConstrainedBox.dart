import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：比较父级约束和 ConstrainedBox 附加的最小、最大尺寸如何共同作用。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@尺寸约束/ConstrainedBox.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '尺寸约束',
);

const demoDescription = '比较父级约束和 ConstrainedBox 附加的最小、最大尺寸如何共同作用。';

// 公共测试器路径

// 使用 ConstrainedBox 小部件包裹一个 Container 小部件。
// ConstrainedBox 设置了大小限制，其中 minWidth 为 200，minHeight 为 100，maxWidth 为 300，maxHeight 为 200。
// Container 被限制在这些尺寸范围内，并显示一个蓝色背景和居中的文本。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ConstrainedBoxDemo(),
    title: 'ConstrainedBox Demo',
  ),
);

class ConstrainedBoxDemo extends StatelessWidget {
  const ConstrainedBoxDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: demoScale.width(200),
          minHeight: demoScale.height(100),
          maxWidth: demoScale.width(300),
          maxHeight: demoScale.height(200),
        ),
        child: Container(
          color: Colors.blue,
          child: const Center(
            child: LegacyText(
              'Constrained Box',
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
      title: const LegacyText('尺寸约束'),
    ),
    body: SafeArea(
      child: const ConstrainedBoxDemo(),
    ),
  ),
);
