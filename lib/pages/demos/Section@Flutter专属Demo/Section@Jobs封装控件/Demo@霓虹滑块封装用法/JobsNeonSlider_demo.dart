import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 JobsNeonSlider 的可拖动轨道和发光强度。接近末端时，示例使用当前位置增加高亮。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@霓虹滑块封装用法/JobsNeonSlider_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsNeonSlider',
    home: JobsNeonSliderTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsNeonSlider 的可拖动轨道和发光强度。接近末端时，示例使用当前位置增加高亮。';

class JobsNeonSliderTeachingDemo extends StatefulWidget {
  const JobsNeonSliderTeachingDemo({super.key});

  @override
  State<JobsNeonSliderTeachingDemo> createState() =>
      _JobsNeonSliderTeachingDemoState();
}

class _JobsNeonSliderTeachingDemoState
    extends State<JobsNeonSliderTeachingDemo> {
  double _value = .52;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsNeonSlider'),
        description: demoDescription,
      ),
      body: Center(
        child: SizedBox(
          width: scale.width(304),
          child: JobsNeonSlider(
            key: const ValueKey('neon'), // 标识霓虹滑块实例。
            value: _value, // 当前值，范围从 0 到 1。
            onChanged: (value) =>
                setState(() => _value = value), // 接收新值并重绘当前组件。
            semanticLabel: 'Neon slider', // 辅助功能朗读的控件名称。
            flash: _value > .9 ? 1 : 0, // 传给绘制层的高亮强度。
          ),
        ),
      ),
    );
  }
}
