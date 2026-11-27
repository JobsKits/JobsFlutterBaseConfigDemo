// 独立运行：flutter run -t "lib/demos/Demo@网格列表/GridViewDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

const demoDescription =
    '滚动网格列表，查看列数、宽高比及间距在网格中的作用。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '网格列表');

// 公共测试器路径

// GridView使用演示
// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(GridViewDemo(), title: 'GridView Demo'),
);

class GridViewDemo extends StatelessWidget {
  const GridViewDemo({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(description: demoDescription, title: const LegacyText('GridView Demo')),
      body: GridView.count(
        crossAxisCount: 2,
        children: List.generate(
          20,
          (index) => GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(itemIndex: index),
                ),
              );
            },
            child: Container(
              color: Colors.teal[100 * (index % 9)],
              child: Center(child: LegacyText('Item $index')),
            ),
          ),
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final int itemIndex;
  const DetailPage({super.key, required this.itemIndex});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: LegacyText('Detail Page - Item $itemIndex'),
      ),
      body: Center(child: LegacyText('Detail Page - Item $itemIndex')),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const GridViewDemo();
