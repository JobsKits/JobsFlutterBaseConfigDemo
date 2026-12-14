import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察 BoxDecoration 的边框、圆角、阴影与渐变怎样组合到同一容器。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@边框阴影渐变/BoxDecoration.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '边框阴影渐变',
);

const demoDescription = '观察 BoxDecoration 的边框、圆角、阴影与渐变怎样组合到同一容器。';

// 公共测试器路径

// 展示了如何为 Container 小部件添加背景颜色、边框、阴影和圆角等效果：
// Container 使用了 BoxDecoration 来设置其外观。
// color 属性设置了背景颜色为蓝色。
// border 属性添加了黑色边框，宽度为 3。
// borderRadius 属性将边框的圆角半径设置为 12。
// boxShadow 属性添加了一个阴影效果。
// gradient 属性设置了从蓝色到紫色的线性渐变背景。

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    BoxDecorationDemo(),
    title: 'BoxDecoration Demo',
  ),
);

class BoxDecorationDemo extends StatelessWidget {
  const BoxDecorationDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: Container(
        width: demoScale.width(200),
        height: demoScale.height(200),
        decoration: DemoDecorations.gradientExample(demoScale),
        child: Center(
          child: LegacyText(
            'BoxDecoration',
            style: AppTextStyles.text(
              color: Colors.white,
              fontSize: demoScale.font(16),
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
      title: const LegacyText('边框阴影渐变'),
    ),
    body: SafeArea(
      child: const BoxDecorationDemo(),
    ),
  ),
);
