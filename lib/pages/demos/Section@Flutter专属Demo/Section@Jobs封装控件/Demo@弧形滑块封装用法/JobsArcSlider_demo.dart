import 'dart:math';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsArcSlider 将本地数值映射到弧形轨道，拖动、方向键或辅助功能操作都会回写同一个值。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@弧形滑块封装用法/JobsArcSlider_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsArcSlider',
    home: JobsArcSliderTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsArcSlider 将本地数值映射到弧形轨道，拖动、方向键或辅助功能操作都会回写同一个值。';

class JobsArcSliderTeachingDemo extends StatefulWidget {
  const JobsArcSliderTeachingDemo({super.key});

  @override
  State<JobsArcSliderTeachingDemo> createState() =>
      _JobsArcSliderTeachingDemoState();
}

class _JobsArcSliderTeachingDemoState extends State<JobsArcSliderTeachingDemo> {
  double _value = .35;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsArcSlider'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: scale.width(220),
              child: JobsArcSlider(
                key: const ValueKey('arc'), // 标识弧形滑块实例。
                value: _value, // 当前值，范围从 0 到 1。
                onChanged: (value) =>
                    setState(() => _value = value), // 用户调整后的新值。
                semanticLabel: 'Arc slider', // 辅助功能朗读的控件名称。
                geometry: const ArcGeometry(
                  gap: 2 * pi / 3, // 轨道缺口的弧度。
                  rotation: pi / 2, // 缺口朝向的弧度。
                ), // 定义弧线的位置和缺口。
              ),
            ),
            Text(
              '${(_value * 100).round()}%',
              style: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
