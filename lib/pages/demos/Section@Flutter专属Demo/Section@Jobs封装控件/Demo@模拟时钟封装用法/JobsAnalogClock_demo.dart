import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 JobsAnalogClock 把传入的固定时间绘制成指针表盘，同时从当前主题读取表盘与指针颜色。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@模拟时钟封装用法/JobsAnalogClock_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsAnalogClock',
    home: JobsAnalogClockTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsAnalogClock 把传入的固定时间绘制成指针表盘，同时从当前主题读取表盘与指针颜色。';

class JobsAnalogClockTeachingDemo extends StatelessWidget {
  const JobsAnalogClockTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsAnalogClock'),
        description: demoDescription,
      ),
      body: Center(
        child: SizedBox.square(
          dimension: scale.width(240),
          child: JobsAnalogClock(
            key: const ValueKey('ten-past-ten'), // 标识时钟实例。
            time: DateTime(
              2026,
              1,
              1,
              10,
              10,
              30,
            ), // 指针显示的时间，本例使用固定数据。
          ),
        ),
      ),
    );
  }
}
