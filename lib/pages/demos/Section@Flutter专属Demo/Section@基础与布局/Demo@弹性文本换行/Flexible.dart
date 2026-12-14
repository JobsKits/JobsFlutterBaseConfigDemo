import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察 Flexible 的约束如何影响长文本换行和剩余空间分配。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@弹性文本换行/Flexible.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '弹性文本换行',
);

const demoDescription = '观察 Flexible 的约束如何影响长文本换行和剩余空间分配。';

// 公共测试器路径

// Flexible 示例: 使用 Flexible 来让 Text 小部件在 Row 中自动换行。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    FlexibleDemo(),
    title: 'Flexible Demo',
  ),
);

class FlexibleDemo extends StatelessWidget {
  const FlexibleDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      margin: EdgeInsets.all(demoScale.radius(16.0)),
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      decoration: DemoDecorations.layoutGuide(demoScale),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(
            Icons.info,
            size: demoScale.radius(24),
            color: Colors.blueAccent,
          ),
          SizedBox(
            width: demoScale.width(8),
          ),
          Flexible(
            child: LegacyText(
              '这是一个长文本，如果超过屏幕宽度，它应该换行显示。文本应该正确换行并完全可见。',
              style: AppTextStyles.text(
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('弹性文本换行'),
    ),
    body: SafeArea(
      child: const Center(
        child: FlexibleDemo(),
      ),
    ),
  ),
);
