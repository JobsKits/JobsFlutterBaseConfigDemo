import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：滑动一列等高数字，观察居中项的索引和松手后的自动吸附。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListWheelScrollView滚轮选择/list_wheel_scroll_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ListWheelScrollView',
    home: ListWheelScrollViewTeachingDemo(),
  ),
);

const listWheelScrollViewDescription =
    '上下拨动滚轮选择 00 到 59，点「回到 30」观察控制器如何按索引定位。itemExtent 规定每项的高度，'
    'FixedExtentScrollPhysics 让滚轮停在完整的一项上。'
    '当经过中心的项目改变时，onSelectedItemChanged 会传回从 0 开始的索引。';

class ListWheelScrollViewTeachingDemo extends StatefulWidget {
  const ListWheelScrollViewTeachingDemo({super.key});

  @override
  State<ListWheelScrollViewTeachingDemo> createState() =>
      _ListWheelScrollViewTeachingDemoState();
}

class _ListWheelScrollViewTeachingDemoState
    extends State<ListWheelScrollViewTeachingDemo> {
  static const _initial = 30;
  final _controller = FixedExtentScrollController(initialItem: _initial);
  int _index = _initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ListWheelScrollView'),
        description: listWheelScrollViewDescription,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(scale.radius(12)),
              child: Text('index = $_index'),
            ),
            Expanded(
              child: ListWheelScrollView.useDelegate(
                key: const ValueKey('list-wheel-scroll-view-example'),
                controller: _controller,
                // 每项等高，滚轮才能从像素偏移换算出居中项。
                itemExtent: scale.height(64),
                physics: const FixedExtentScrollPhysics(),
                useMagnifier: true,
                magnification: 1.2,
                onSelectedItemChanged: (index) =>
                    setState(() => _index = index),
                // 只为当前视口需要的索引创建组件。
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: 60,
                  builder: (context, index) {
                    final label = index.toString().padLeft(2, '0');
                    return Center(
                      child: index == _index
                          ? Chip(label: Text(label))
                          : Text(label, style: theme.textTheme.titleMedium),
                    );
                  },
                ),
              ),
            ),
            TextButton(
              // 控制器把索引换算成滚动距离，选中值仍由上面的回调同步。
              onPressed: () => _controller.animateToItem(
                _initial,
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOut,
              ),
              child: const Text('回到 30'),
            ),
          ],
        ),
      ),
    );
  }
}
