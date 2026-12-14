import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@滚动指示器控制/ShowsVerticalScrollIndicator.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 ScrollViewWithScrollbar 让本地滚动内容与始终可见的指示条共用同一个控制器。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@滚动指示器封装用法/ScrollViewWithScrollbar_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ScrollViewWithScrollbar',
    home: ScrollViewWithScrollbarTeachingDemo(),
  ),
);

const demoDescription = '演示 ScrollViewWithScrollbar 让本地滚动内容与始终可见的指示条共用同一个控制器。';

class ScrollViewWithScrollbarTeachingDemo extends StatelessWidget {
  const ScrollViewWithScrollbarTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ScrollViewWithScrollbar'),
        description: demoDescription,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: scale.width(12),
        ),
        child: const ScrollViewWithScrollbar(
          key: ValueKey('persistent-scrollbar'), // 标识滚动视图实例。内容和控制器由控件内部提供。
        ),
      ),
    );
  }
}
