import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@胶囊按钮切页/JobsSegmentTabs.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 SegmentBar 把固定本地选项显示为可横向滚动的分段选择条，父页面保存当前选中索引。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@分段选择条封装用法/SegmentBar_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'SegmentBar',
    home: SegmentBarTeachingDemo(),
  ),
);

const demoDescription = '演示 SegmentBar 把固定本地选项显示为可横向滚动的分段选择条，父页面保存当前选中索引。';

class SegmentBarTeachingDemo extends StatefulWidget {
  const SegmentBarTeachingDemo({super.key});

  @override
  State<SegmentBarTeachingDemo> createState() => _SegmentBarTeachingDemoState();
}

class _SegmentBarTeachingDemoState extends State<SegmentBarTeachingDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('SegmentBar'),
        description: demoDescription,
      ),
      body: Padding(
        padding: EdgeInsets.all(scale.width(16)),
        child: SegmentBar(
          key: const ValueKey('local-segments'), // 标识分段条实例。
          items: const ['All', 'Photos', 'Notes', 'Books'], // 各分段按钮的文字。
          currentIndex: _selected, // 当前选中的索引。
          onTap: (index) => setState(() => _selected = index), // 点击后把索引返回给调用页。
        ),
      ),
    );
  }
}
