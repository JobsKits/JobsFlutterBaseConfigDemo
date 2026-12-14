import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@胶囊按钮切页/JobsSegmentTabs.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 SegmentChip 用选中状态切换填色及文字，通过点击回调改变本地选择。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@胶囊选项封装用法/SegmentChip_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'SegmentChip',
    home: SegmentChipTeachingDemo(),
  ),
);

const demoDescription = '演示 SegmentChip 用选中状态切换填色及文字，通过点击回调改变本地选择。';

class SegmentChipTeachingDemo extends StatefulWidget {
  const SegmentChipTeachingDemo({super.key});

  @override
  State<SegmentChipTeachingDemo> createState() =>
      _SegmentChipTeachingDemoState();
}

class _SegmentChipTeachingDemoState extends State<SegmentChipTeachingDemo> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('SegmentChip'),
        description: demoDescription,
      ),
      body: Center(
        child: SizedBox(
          width: scale.width(136),
          child: SegmentChip(
            key: const ValueKey('favorites-segment'), // 标识胶囊实例。
            text: 'Favorites', // 胶囊内显示的简短文本。
            selected: _selected, // 控制当前的选中样式。
            onTap: () =>
                setState(() => _selected = !_selected), // 点击后由调用方更新选中状态。
          ),
        ),
      ),
    );
  }
}
