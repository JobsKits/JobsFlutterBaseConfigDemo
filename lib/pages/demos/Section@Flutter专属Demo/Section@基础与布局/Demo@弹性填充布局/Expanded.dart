import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：比较 Row 中固定宽度和 Expanded 分配到的剩余空间。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@弹性填充布局/Expanded.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '弹性填充布局',
);

const demoDescription = '比较 Row 中固定宽度和 Expanded 分配到的剩余空间。';

// 公共测试器路径

// 展示了如何在 Column 或 Row 中使用 Expanded 小部件来填充可用空间：
// Column 包含三个 Container 小部件。
// 第一个 Container 和最后一个 Container 有固定的高度 100。
// 中间的 Container 被 Expanded 小部件包裹，这样它将占据剩余的可用空间。
// 每个 Container 具有不同的背景颜色以便于区分。
// Expanded 小部件的作用是使其子小部件在主轴方向上填充所有可用的剩余空间。
// 在这个例子中，绿色的 Container 将扩展以填充除红色和蓝色 Container 占用空间之外的所有剩余空间。\
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ExpandedDemo(),
    title: 'Expanded Demo',
  ),
);

class ExpandedDemo extends StatelessWidget {
  const ExpandedDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Expanded Demo'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.red,
            height: demoScale.height(100),
            child: const Center(
              child: LegacyText('Fixed Height Container'),
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.green,
              child: const Center(
                child: LegacyText('Expanded Container'),
              ),
            ),
          ),
          Container(
            color: Colors.blue,
            height: demoScale.height(100),
            child: const Center(
              child: LegacyText('Fixed Height Container'),
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const ExpandedDemo();
