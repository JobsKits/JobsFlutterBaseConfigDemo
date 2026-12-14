import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：通过 Flexible 限制空间并交给 Wrap 排布，观察标签随宽度变化换行。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@弹性与换行组合/Flexible+Wrap.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '弹性与换行组合',
);

const demoDescription = '通过 Flexible 限制空间并交给 Wrap 排布，观察标签随宽度变化换行。';

// 公共测试器路径

// FlexibleWrapDemo: 展示 Row 包含一个图标和一个会换行的文本的示例小部件。
// Row: 主容器，包含一个 Icon 和一个 Flexible 小部件。
// Flexible: 允许子小部件（Wrap）在 Row 中扩展和收缩，从而实现文本换行。
// Wrap: 确保文本在超过可用宽度时换行。
// Text: 文本小部件，在必要时换行。
// 这种设置确保了当文本超过屏幕宽度时，文本会自动换行，同时仍然是 Row 布局的一部分。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    FlexibleWrapDemo(),
    title: 'Flexible + Wrap Demo',
  ),
);

class FlexibleWrapDemo extends StatelessWidget {
  const FlexibleWrapDemo({super.key});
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
      title: const LegacyText('弹性与换行组合'),
    ),
    body: SafeArea(
      child: const Center(
        child: FlexibleWrapDemo(),
      ),
    ),
  ),
);
