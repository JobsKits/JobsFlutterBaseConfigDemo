import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsGeometryClock 提供与页面生命周期绑定的动画时钟。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@几何动画时钟封装用法/JobsGeometryClock_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsGeometryClock',
    home: JobsGeometryClockTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsGeometryClock 提供与页面生命周期绑定的动画时钟。暂停时冻结经过时间，重新开启后继续累积。';

class JobsGeometryClockTeachingDemo extends StatefulWidget {
  const JobsGeometryClockTeachingDemo({super.key});

  @override
  State<JobsGeometryClockTeachingDemo> createState() =>
      _JobsGeometryClockTeachingDemoState();
}

class _JobsGeometryClockTeachingDemoState
    extends State<JobsGeometryClockTeachingDemo> {
  bool _paused = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsGeometryClock'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JobsGeometryClock(
              key: const ValueKey('ticker'), // 标识时钟实例。
              builder: (context, elapsed) => Text(
                '${elapsed.toStringAsFixed(2)} s',
                style: AppTextStyles.sized(
                  fontSize: scale.font(30),
                ),
              ), // 每帧用累计秒数重构内容。
              onTick: null, // 可监听每次有效计时更新。
              paused: _paused, // 开关为 true 时冻结计时。
            ),
            SizedBox(
              height: scale.height(12),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _paused = !_paused),
              child: Text(
                _paused ? 'Resume' : 'Pause',
                style: AppTextStyles.sized(
                  fontSize: scale.font(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
