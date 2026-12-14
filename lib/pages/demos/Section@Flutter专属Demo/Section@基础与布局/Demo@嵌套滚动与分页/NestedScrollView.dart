import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：切换标签并滚动内容，观察多页列表与共享页头的滚动配合。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@嵌套滚动与分页/NestedScrollView.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '嵌套滚动与分页',
);

const demoDescription = '切换标签并滚动内容，观察多页列表与共享页头的滚动配合。';

// void main() => runApp(const JobsMaterialRunner(NestedScrollViewDemoPage(),
//     title: 'NestedScrollView Demo'));

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    SimpleNestedScrollDemo(),
    title: 'NestedScrollView Demo',
  ),
);

class NestedScrollViewDemoPage extends StatelessWidget {
  const NestedScrollViewDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return DefaultTabController(
      length: 3,
      child: NestedScrollView(
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              title: const LegacyText('NestedScrollView Demo'),
              pinned: true,
              floating: true,
              expandedHeight: demoScale.height(200),
              forceElevated: innerBoxIsScrolled,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: Colors.blue.shade200,
                  alignment: Alignment.center,
                  child: LegacyText(
                    'Header',
                    style: AppTextStyles.text(
                      fontSize: demoScale.font(28),
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              bottom: TabBar(
                tabs: [
                  Tab(
                    text: legacyControlLabel(context, 'News'),
                  ),
                  Tab(
                    text: legacyControlLabel(context, 'Sports'),
                  ),
                  Tab(
                    text: legacyControlLabel(context, 'Tech'),
                  ),
                ],
              ),
            ),
          ];
        },
        body: const TabBarView(
          children: [
            _TabList(
              title: 'News',
            ),
            _TabList(
              title: 'Sports',
            ),
            _TabList(
              title: 'Tech',
            ),
          ],
        ),
      ),
    );
  }
}

class _TabList extends StatelessWidget {
  final String title;

  const _TabList({required this.title});

  @override
  Widget build(BuildContext context) {
    // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
    return ListView.builder(
      // 这里故意不传 controller
      // 让 NestedScrollView 提供的 PrimaryScrollController 接管
      itemCount: 30,
      itemBuilder: (context, index) {
        return ListTile(
          title: LegacyText('$title Item $index'),
        );
      },
    );
  }
}

class SimpleNestedScrollDemo extends StatelessWidget {
  const SimpleNestedScrollDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              title: const LegacyText('Simple NestedScrollView'),
              pinned: true,
              expandedHeight: demoScale.height(180),
              forceElevated: innerBoxIsScrolled,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: Colors.orange.shade200,
                  alignment: Alignment.center,
                  child: LegacyText(
                    'Expandable Header',
                    style: AppTextStyles.text(
                      fontSize: demoScale.font(24),
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: ListView.builder(
          itemCount: 40,
          itemBuilder: (context, index) {
            return ListTile(
              title: LegacyText('Item $index'),
            );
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
      title: const LegacyText('嵌套滚动与分页'),
    ),
    body: SafeArea(
      child: const NestedScrollViewDemoPage(),
    ),
  ),
);
