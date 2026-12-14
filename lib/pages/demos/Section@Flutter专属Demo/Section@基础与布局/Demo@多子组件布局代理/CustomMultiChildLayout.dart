import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：按子节点标识分配约束和坐标，观察 MultiChildLayoutDelegate 的定位流程。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@多子组件布局代理/CustomMultiChildLayout.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '多子组件布局代理',
);

const demoDescription = '按子节点标识分配约束和坐标，观察 MultiChildLayoutDelegate 的定位流程。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    CustomLayoutApp(),
    title: '📐 CustomMultiChildLayout 示例',
  ),
);

class CustomLayoutApp extends StatelessWidget {
  const CustomLayoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomMultiChildLayout(
        delegate: MyCustomLayoutDelegate(
          JobsDemoScale.of(context),
        ),
        children: [
          LayoutId(
            id: 'topLeft',
            child: box(Colors.red, '左上'),
          ),
          LayoutId(
            id: 'topRight',
            child: box(Colors.green, '右上'),
          ),
          LayoutId(
            id: 'bottomCenter',
            child: box(Colors.blue, '下中'),
          ),
        ],
      ),
    );
  }

  static Widget box(Color color, String label) {
    return Container(
      color: color,
      alignment: Alignment.center,
      child: LegacyText(
        label,
        style: AppTextStyles.white,
      ),
    );
  }
}

/// 具体的布局逻辑
class MyCustomLayoutDelegate extends MultiChildLayoutDelegate {
  MyCustomLayoutDelegate(this.scale);

  final JobsDemoScale scale;

  @override
  void performLayout(Size size) {
    if (hasChild('topLeft')) {
      layoutChild(
        'topLeft',
        BoxConstraints.tightFor(
          width: scale.width(80),
          height: scale.height(50),
        ),
      );
      positionChild(
        'topLeft',
        const Offset(0, 0),
      );
    }

    if (hasChild('topRight')) {
      final childSize = layoutChild(
        'topRight',
        BoxConstraints.tightFor(
          width: scale.width(80),
          height: scale.height(50),
        ),
      );
      positionChild(
        'topRight',
        Offset(
          size.width - childSize.width,
          0,
        ),
      );
    }

    if (hasChild('bottomCenter')) {
      final childSize = layoutChild(
        'bottomCenter',
        BoxConstraints.tightFor(
          width: scale.width(100),
          height: scale.height(60),
        ),
      );
      positionChild(
        'bottomCenter',
        Offset(
          (size.width - childSize.width) / 2,
          size.height - childSize.height,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(covariant MyCustomLayoutDelegate oldDelegate) =>
      oldDelegate.scale.factor != scale.factor;
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('多子组件布局代理'),
    ),
    body: SafeArea(
      child: const CustomLayoutApp(),
    ),
  ),
);
