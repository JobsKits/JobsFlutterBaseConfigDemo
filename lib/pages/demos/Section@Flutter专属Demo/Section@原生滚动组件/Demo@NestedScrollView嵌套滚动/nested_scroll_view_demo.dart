import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

// 作用：两个标签共用一个可滚走的页头，各自保留列表的滚动位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@NestedScrollView嵌套滚动/nested_scroll_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'NestedScrollView',
    home: NestedScrollViewTeachingDemo(),
  ),
);

const nestedScrollViewDescription =
    '在 A 列表上向上拖动，先收起共享页头，再继续滚动列表。'
    '切到 B，滚动几行再切回 A，观察两页的阅读位置。'
    'NestedScrollView 协调外层页头与内层列表，PageStorageKey 区分每个标签的滚动位置。';

class NestedScrollViewTeachingDemo extends StatelessWidget {
  const NestedScrollViewTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    const tabs = ['A', 'B'];
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('NestedScrollView'),
        description: nestedScrollViewDescription,
      ),
      body: SafeArea(
        // TabBar 和 TabBarView 共用这一层提供的标签控制器，离页时自动释放。
        child: DefaultTabController(
          length: tabs.length,
          child: NestedScrollView(
            key: const ValueKey('nested-scroll-view-example'),
            // 外层只放需要收起的页头，标签栏留在 body 顶部。
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: ColoredBox(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: scale.height(44),
                    ),
                    child: Text(
                      'headerSliverBuilder',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.text(
                        color: colors.onPrimaryContainer,
                        fontSize: scale.font(18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            body: Column(
              children: [
                TabBar(
                  tabs: [
                    for (final tab in tabs)
                      Tab(
                        text: tab,
                      ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final tab in tabs)
                        ListView.builder(
                          // 切回标签时按键名恢复本路由内的滚动位置。
                          key: PageStorageKey<String>(tab),
                          // 接入 NestedScrollView 提供的主控制器，让内外层接力滚动。
                          primary: true,
                          itemCount: 40,
                          itemBuilder: (context, index) => ListTile(
                            title: Text('$tab${index + 1}'),
                            tileColor: index.isEven
                                ? colors.surfaceContainerLow
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
