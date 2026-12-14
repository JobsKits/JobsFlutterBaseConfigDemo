import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：通过 LayoutBuilder 读取父级约束，按可用宽度切换布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@响应式布局/LayoutBuilder.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '响应式布局',
);

const demoDescription = '通过 LayoutBuilder 读取父级约束，按可用宽度切换布局。';

// 根据父小部件的大小动态构建布局：
// LayoutBuilder 被用作 Container 的子小部件。
// LayoutBuilder 的 builder 方法提供一个 BuildContext 和 BoxConstraints 对象。
// 根据 BoxConstraints 的 maxWidth 属性，决定显示不同的子小部件：
// 如果 maxWidth 大于 200，显示绿色背景的 Container，并显示文本 "Large Container"。
// 如果 maxWidth 小于或等于 200，显示红色背景的 Container，并显示文本 "Small Container"。
// 外层 Container 设置了宽度和高度为 300，用于测试目的。
// 通过这种方式，您可以根据父小部件的大小动态地构建不同的布局。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    LayoutBuilderDemo(),
    title: 'LayoutBuilder Demo',
  ),
);

class LayoutBuilderDemo extends StatelessWidget {
  const LayoutBuilderDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: demoScale.width(300),
        height: demoScale.height(300),
        color: colors.surfaceContainerHighest,
        // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > demoScale.width(200)) {
              return Container(
                color: colors.primaryContainer,
                child: Center(
                  child: LegacyText(
                    'Large Container',
                    style: AppTextStyles.colored(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              );
            } else {
              return Container(
                color: colors.tertiaryContainer,
                child: Center(
                  child: LegacyText(
                    'Small Container',
                    style: AppTextStyles.colored(
                      color: colors.onTertiaryContainer,
                    ),
                  ),
                ),
              );
            }
          },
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
      title: const LegacyText('响应式布局'),
    ),
    body: SafeArea(
      child: const LayoutBuilderDemo(),
    ),
  ),
);
