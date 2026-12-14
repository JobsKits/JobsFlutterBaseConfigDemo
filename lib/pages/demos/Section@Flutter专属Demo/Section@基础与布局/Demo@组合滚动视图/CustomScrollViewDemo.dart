import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：观察多个区段如何组成一个共同滚动的视图。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@组合滚动视图/CustomScrollViewDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '组合滚动视图',
);

const demoDescription = '观察多个区段如何组成一个共同滚动的视图。';

// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    CustomScrollViewDemo(),
    title: 'CustomScrollView Demo',
  ),
);

class CustomScrollViewDemo extends StatelessWidget {
  const CustomScrollViewDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('CustomScrollView Demo'),
      ),
      // CustomScrollView 接收 slivers，让不同滚动区段共用同一个滚动位置。
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: demoScale.height(150.0),
            flexibleSpace: FlexibleSpaceBar(
              title: LegacyText('Demo'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (
                BuildContext context,
                int index,
              ) {
                return GestureDetector(
                  onTap: () {
                    // push 把新路由放到当前页面上方。异步结果等目标页 pop 后才返回。
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          itemIndex: index,
                        ),
                      ),
                    );
                  },
                  child: ListTile(
                    title: LegacyText('Item $index'),
                  ),
                );
              },
              childCount: 20,
            ),
          ),
          SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (
                BuildContext context,
                int index,
              ) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          itemIndex: index,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.teal[100 * (index % 9)],
                    child: Center(
                      child: LegacyText('Grid Item $index'),
                    ),
                  ),
                );
              },
              childCount: 20,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
            ),
          ),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final int itemIndex;
  const DetailPage({
    super.key,
    required this.itemIndex,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: LegacyText('Detail Page - Item $itemIndex'),
      ),
      body: Center(
        child: LegacyText('Detail Page - Item $itemIndex'),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const CustomScrollViewDemo();
