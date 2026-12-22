import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：让一组内容作为一个 child 滚动，对照纵向 Column 和横向 Row。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'SingleChildScrollView',
    home: SingleChildScrollViewTeachingDemo(),
  ),
);

const _verticalCode = '''SingleChildScrollView(
  scrollDirection: Axis.vertical,
  child: Column(children: items),
)''';
const _horizontalCode = '''SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(children: items),
)''';

const singleChildScrollViewDescription =
    '''
把一块比屏幕大的内容放进可滚动的窗口，类似在 iOS 的 UIScrollView 中放入一个内容视图。拖动时看底部的 offset，它表示沿滚动轴移动的逻辑像素数。

纵向滚动
$_verticalCode

横向滚动
$_horizontalCode

切换方向时回到起点。点「起点」立即跳回，点「终点」平滑滚到末尾。这个例子只有少量内容，会一次构建所有子项。很长的同类列表请看 ListView.builder。''';

class SingleChildScrollViewTeachingDemo extends StatefulWidget {
  const SingleChildScrollViewTeachingDemo({super.key});

  @override
  State<SingleChildScrollViewTeachingDemo> createState() =>
      _SingleChildScrollViewTeachingDemoState();
}

class _SingleChildScrollViewTeachingDemoState
    extends State<SingleChildScrollViewTeachingDemo> {
  final _controller = ScrollController();
  // 切换平台会替换 Scrollbar 的内部组件。让滚动视图随原位置一起迁移，
  // 避免新旧视图在同一帧同时绑定控制器。
  final _viewportKey = GlobalKey();
  Axis _axis = Axis.vertical;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final vertical = _axis == Axis.vertical;
    final items = [
      for (final (index, tip) in _tips.indexed)
        SizedBox(
          // 横向滚动时宽度没有上限，给每段文字限定换行宽度。
          width: vertical ? null : scale.width(280),
          child: Card.filled(
            margin: EdgeInsets.all(scale.radius(4)),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: scale.width(16),
                vertical: scale.height(10),
              ),
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(tip.$1),
              subtitle: Text(tip.$2),
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('SingleChildScrollView'),
        description: singleChildScrollViewDescription,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SegmentedButton<Axis>(
              segments: const [
                ButtonSegment(
                  value: Axis.vertical,
                  label: Text('纵向 · Column'),
                ),
                ButtonSegment(
                  value: Axis.horizontal,
                  label: Text('横向 · Row'),
                ),
              ],
              selected: {_axis},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                // 两个方向的滚动范围不同，先取消惯性并回到原点。
                _controller.jumpTo(0);
                setState(() => _axis = selection.single);
              },
            ),
            // 横屏或大字模式优先保留操作空间，问号页始终能查看两种写法。
            if (MediaQuery.sizeOf(context).height > scale.height(480) &&
                MediaQuery.textScalerOf(context).scale(14) <= 21)
              Padding(
                padding: EdgeInsets.only(top: scale.height(12)),
                child: SelectableText(
                  vertical ? _verticalCode : _horizontalCode,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            // 外层 Flexible 限制视口高度。内部 Column 要能自然长高，
            // 在它的滚动方向上用 Expanded 会拿不到有限的剩余空间。
            Flexible(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  scrollbars: false, // 桌面端也只显示下方手动添加的滚动条。
                ),
                child: Scrollbar(
                  controller: _controller,
                  thumbVisibility: true,
                  child: KeyedSubtree(
                    key: _viewportKey,
                    child: SingleChildScrollView(
                      key: const ValueKey('single-child-scroll-view-example'),
                      scrollDirection: _axis,
                      controller: _controller, // 与滚动条共用同一个滚动位置。
                      padding: EdgeInsets.all(scale.radius(12)),
                      // 只接收一个 child，多个内容块由 Column 或 Row 负责排版。
                      child: vertical
                          ? Column(children: items)
                          : Row(children: items),
                    ),
                  ),
                ),
              ),
            ),
            Wrap(
              spacing: scale.width(12),
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _controller.jumpTo(0),
                  child: Text(tr(context, '起点')),
                ),
                // 滚动通知只更新读数，首帧绑定视口之前不能读取 offset。
                ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final offset = _controller.hasClients
                        ? _controller.offset
                        : 0;
                    return Text('offset = ${offset.round()}');
                  },
                ),
                TextButton(
                  onPressed: () {
                    // 内容尺寸在布局后才确定，点击时读取当前的最大偏移。
                    _controller.animateTo(
                      _controller.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOut,
                    );
                  },
                  child: Text(tr(context, '终点')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _tips = [
  ('child', '只放一个子组件，试着把这组卡片一起滚走。'),
  ('scrollDirection', '切换上方按钮，观察滚动方向与排列方式。'),
  ('padding', '内边距随内容滚动。到达边缘时能看见留白。'),
  ('controller', '拖动卡片，底部读数会跟着变化。'),
  ('offset', '从起点滚过的距离，类似 iOS 的 contentOffset 在当前轴上的分量。'),
  ('Scrollbar', '滑块的长度反映可见内容所占的比例。'),
  ('physics', '松开手指，观察当前平台的惯性和边界效果。'),
  ('animateTo', '点「终点」，观察读数如何连续增加。'),
  ('maxScrollExtent', '内容越长，可以滚动的距离就越大。'),
  ('jumpTo', '点「起点」，立即回到第一张卡片。'),
];
