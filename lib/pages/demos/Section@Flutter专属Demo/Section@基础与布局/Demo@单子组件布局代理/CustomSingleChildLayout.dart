import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：通过 SingleChildLayoutDelegate 控制一个子节点的尺寸与位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@单子组件布局代理/CustomSingleChildLayout.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '单子组件布局代理',
);

const demoDescription = '通过 SingleChildLayoutDelegate 控制一个子节点的尺寸与位置。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    CustomSingleLayoutApp(),
    title: '📐 CustomSingleChildLayout 示例',
  ),
);

class CustomSingleLayoutApp extends StatelessWidget {
  const CustomSingleLayoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      width: demoScale.width(300),
      height: demoScale.height(200),
      color: Colors.grey.shade300,
      child: CustomSingleChildLayout(
        delegate: MySingleChildDelegate(),
        child: Container(
          width: demoScale.width(100),
          height: demoScale.height(60),
          color: Colors.blue,
          alignment: Alignment.center,
          child: const LegacyText(
            'Hello',
            style: AppTextStyles.white,
          ),
        ),
      ),
    );
  }
}

class MySingleChildDelegate extends SingleChildLayoutDelegate {
  @override
  Offset getPositionForChild(Size size, Size childSize) {
    // 子组件放在底部中间
    return Offset(
      (size.width - childSize.width) / 2,
      size.height - childSize.height,
    );
  }

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  bool shouldRelayout(covariant SingleChildLayoutDelegate oldDelegate) => false;
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('单子组件布局代理'),
    ),
    body: SafeArea(
      child: const Center(
        child: CustomSingleLayoutApp(),
      ),
    ),
  ),
);
