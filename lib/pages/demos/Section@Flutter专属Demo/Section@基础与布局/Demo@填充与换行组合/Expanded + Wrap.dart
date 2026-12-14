import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在弹性区域内摆放可换行的子项，观察 Expanded 与 Wrap 各自承担的布局作用。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@填充与换行组合/Expanded + Wrap.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '填充与换行组合',
);

const demoDescription = '在弹性区域内摆放可换行的子项，观察 Expanded 与 Wrap 各自承担的布局作用。';

// 公共测试器路径

// Row: 主容器，包含一个 Icon 和一个 Expanded 小部件。
// Expanded: 允许子小部件（Wrap）在 Row 中扩展和收缩，从而实现文本换行。
// Wrap: 确保文本在超过可用宽度时换行。
// Text: 文本小部件，在必要时换行。
// 这种设置确保了当文本超过屏幕宽度时，文本会自动换行，同时仍然是 Row 布局的一部分。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ExpandedWrapDemo(),
    title: 'Expanded + Wrap Demo',
  ),
);

class ExpandedWrapDemo extends StatelessWidget {
  const ExpandedWrapDemo({super.key});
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
          Expanded(
            child: Wrap(
              children: [
                LegacyText(
                  '这是一个长文本，如果超过屏幕宽度，它应该换行显示。文本应该正确换行并完全可见。',
                  style: AppTextStyles.text(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
      title: const LegacyText('填充与换行组合'),
    ),
    body: SafeArea(
      child: const Center(
        child: ExpandedWrapDemo(),
      ),
    ),
  ),
);
