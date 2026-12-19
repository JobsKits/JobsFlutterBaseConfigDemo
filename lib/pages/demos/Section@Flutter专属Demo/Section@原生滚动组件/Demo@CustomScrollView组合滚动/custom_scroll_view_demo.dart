import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

// 作用：用一个滚动视口串起普通标题、网格和长列表。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@CustomScrollView组合滚动/custom_scroll_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CustomScrollView',
    home: CustomScrollViewTeachingDemo(),
  ),
);

const customScrollViewDescription =
    '从网格向上拖动，标题和六个格子会一起滚出屏幕，接着显示四十行列表。'
    'CustomScrollView 让这些区块共用一个滚动位置。普通标题用 SliverToBoxAdapter 接入，'
    'SliverGrid 和 SliverList 则按需构建格子与行。';

class CustomScrollViewTeachingDemo extends StatelessWidget {
  const CustomScrollViewTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final spacing = scale.radius(8);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CustomScrollView'),
        description: customScrollViewDescription,
      ),
      body: SafeArea(
        child: CustomScrollView(
          key: const ValueKey('custom-scroll-view-example'),
          // slivers 按顺序排布各区块，网格和列表都由外层视口统一滚动。
          slivers: [
            // ListTile 是普通组件，需通过适配器放进 slivers。
            const SliverToBoxAdapter(
              child: ListTile(
                title: Text('SliverGrid'),
                trailing: Text('3 × 2'),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: scale.width(16),
              ),
              sliver: SliverGrid.builder(
                // 网格代理决定每行几格以及格子之间的距离。
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: scale.height(76),
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                ),
                itemCount: 6,
                itemBuilder: (context, index) => ColoredBox(
                  color: colors.primaryContainer,
                  child: Center(
                    child: Text(
                      'G${index + 1}',
                      style: AppTextStyles.text(
                        color: colors.onPrimaryContainer,
                        fontSize: scale.font(18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: ListTile(
                title: Text('SliverList'),
                trailing: Text('40'),
              ),
            ),
            // 视口需要显示或预建某一行时才调用 itemBuilder，索引从 0 开始。
            SliverList.builder(
              itemCount: 40,
              itemBuilder: (context, index) => ListTile(
                title: Text('L${index + 1}'),
                tileColor: index.isEven ? colors.surfaceContainerLow : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
