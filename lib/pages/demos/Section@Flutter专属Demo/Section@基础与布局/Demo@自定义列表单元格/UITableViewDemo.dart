import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：浏览自定义列表单元格，观察图文排布、行分隔和点击交互。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自定义列表单元格/UITableViewDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '自定义列表单元格',
);

const demoDescription = '浏览自定义列表单元格，观察图文排布、行分隔和点击交互。';

// 公共测试器路径

// 演示了类似于iOS.UITableView的效果： ListView + 自定义Cell + 点击Cell跳转到DetailPage
// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyListView(),
    title: 'Flutter TableView',
  ),
);

/// UITableView
class MyListView extends StatelessWidget {
  const MyListView({super.key});
  @override
  Widget build(BuildContext context) {
    // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
    return ListView.builder(
      itemCount: 50, // 假设有50个项目
      itemBuilder: (BuildContext context, int index) {
        // 返回自定义的单元格
        return MyCell(
          index: index,
          onTap: () {
            // 点击单元格时，跳转到DetailPage
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPage(
                  index: index,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// UITableViewCell
class MyCell extends StatelessWidget {
  final int index;
  final VoidCallback onTap;
  const MyCell({
    super.key,
    required this.index,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: demoScale.height(100),
        padding: EdgeInsets.all(demoScale.radius(8.0)),
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LegacyText(
              'Item $index',
              style: AppTextStyles.text(
                fontWeight: FontWeight.bold,
                fontSize: demoScale.font(18.0),
              ),
            ),
            SizedBox(
              height: demoScale.height(8.0),
            ),
            LegacyText(
              'Subtitle $index',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(16.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 子页面
class DetailPage extends StatelessWidget {
  final int index;
  const DetailPage({
    super.key,
    required this.index,
  });
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Detail Page'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LegacyText(
              'Detail for Item $index',
              style: AppTextStyles.text(
                fontSize: demoScale.font(24.0),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: demoScale.height(16.0),
            ),
            ElevatedButton(
              onPressed: () {
                // 点击返回按钮，返回到ListView页面
                Navigator.pop(context);
              },
              child: const LegacyText('Back'),
            ),
          ],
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
      title: const LegacyText('自定义列表单元格'),
    ),
    body: SafeArea(
      child: const MyListView(),
    ),
  ),
);
