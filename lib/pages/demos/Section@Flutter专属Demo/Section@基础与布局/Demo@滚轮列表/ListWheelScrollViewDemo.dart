import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：拨动滚轮列表，观察条目曲面展示与选中位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@滚轮列表/ListWheelScrollViewDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '滚轮列表',
);

const demoDescription = '拨动滚轮列表，观察条目曲面展示与选中位置。';

// 公共测试器路径

// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ListWheelScrollViewDemo(),
    title: 'ListWheelScrollView Demo',
  ),
);

class ListWheelScrollViewDemo extends StatelessWidget {
  const ListWheelScrollViewDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return ListWheelScrollView(
      itemExtent: demoScale.height(50),
      children: List.generate(
        20,
        (index) => GestureDetector(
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
          child: Container(
            color: Colors.teal[100 * (index % 9)],
            child: Center(
              child: LegacyText('Item $index'),
            ),
          ),
        ),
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

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('滚轮列表'),
    ),
    body: SafeArea(
      child: const ListWheelScrollViewDemo(),
    ),
  ),
);
