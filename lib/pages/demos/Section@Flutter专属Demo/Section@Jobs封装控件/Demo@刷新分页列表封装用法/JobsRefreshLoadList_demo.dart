import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_refresh_load/jobs_refresh_load.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsRefreshLoadList 用固定本地样本完成刷新和分页，观察交替行背景、加载页脚和无更多状态。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@刷新分页列表封装用法/JobsRefreshLoadList_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsRefreshLoadList',
    home: JobsRefreshLoadListTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsRefreshLoadList 用固定本地样本完成刷新和分页，观察交替行背景、加载页脚和无更多状态。';

class JobsRefreshLoadListTeachingDemo extends StatefulWidget {
  const JobsRefreshLoadListTeachingDemo({super.key});

  @override
  State<JobsRefreshLoadListTeachingDemo> createState() =>
      _JobsRefreshLoadListTeachingDemoState();
}

class _JobsRefreshLoadListTeachingDemoState
    extends State<JobsRefreshLoadListTeachingDemo> {
  static const _books = [
    'The Little Prince',
    'The Hobbit',
    'Pride and Prejudice',
    'The Secret Garden',
    'Anne of Green Gables',
    'Persuasion',
    'A Study in Scarlet',
    'Treasure Island',
    'The Wind in the Willows',
  ];

  late final _controller = JobsRefreshLoadController<String>(
    fetchPage: (page, size) async {
      await Future<void>.delayed(
        const Duration(
          milliseconds: 240,
        ),
      );
      return _books.skip((page - 1) * size).take(size).toList();
    }, // 按页从本地固定数据中截取。
    pageSize: 5, // 每页最多五条。
    historyKey: null, // 刷新时间仅驻留内存。
    now: null, // 使用当前时间记录完成时刻。
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    Widget label(String text) => Padding(
      padding: EdgeInsets.all(scale.width(12)),
      child: Center(
        child: Text(
          text,
          style: AppTextStyles.sized(
            fontSize: scale.font(14),
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsRefreshLoadList'),
        description: demoDescription,
      ),
      body: JobsRefreshLoadList<String>(
        key: const ValueKey('local-collection'), // 标识分页列表实例。
        controller: _controller, // 提供数据、分页和刷新状态。
        itemBuilder:
            (
              context,
              item,
              index,
            ) => ListTile(
              title: Text(
                item,
                style: AppTextStyles.sized(
                  fontSize: scale.font(16),
                ),
              ),
            ), // 使用模型和索引构造每行。
        separatorBuilder: (context, index) => Divider(
          height: scale.height(1),
        ), // 相邻行之间的分隔。
        padding: EdgeInsets.symmetric(
          horizontal: scale.width(16),
        ), // 列表内边距。
        physics: JobsRefreshScrollPhysics(
          parent: const AlwaysScrollableScrollPhysics(),
          maxOverscroll: scale.height(104),
        ), // 滚动行为与过拉上限。
        refreshColor: colors.primary, // Flutter 样式刷新反馈的颜色。
        zebra: true, // 打开奇偶行交替填色。
        zebraOddColor: colors.surfaceContainerLow, // 奇数行背景。
        zebraEvenColor: colors.surface, // 偶数行背景。
        emptyBuilder: (context) => JobsEmptyState(
          title: 'No books',
          onReload: _controller.refresh,
        ), // 空数据占位与重载入口。
        loadingBuilder: (context) => label('Loading'), // 刷新时尚无数据的占位。
        footerLoadingBuilder: (context) => label('Loading more'), // 正在加载下一页的页脚。
        footerNoMoreBuilder: (context) => label('End of list'), // 没有下一页时的页脚。
        scrollDirection: Axis.vertical, // 列表的主轴方向。
        reverse: false, // 是否反转首尾呈现。
        horizontalItemExtent: scale.width(200), // 仅横向模式使用的条目宽度。
        autoLoadMore: false, // 关闭接近末端自动加载，便于观察手势触发。
      ),
    );
  }
}
