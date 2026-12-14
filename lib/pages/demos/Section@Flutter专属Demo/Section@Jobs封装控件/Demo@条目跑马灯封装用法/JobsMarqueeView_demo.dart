import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsMarqueeView 用本地条目构建横向跑马灯，样式、方向和滚动模式由调用方配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@条目跑马灯封装用法/JobsMarqueeView_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsMarqueeView',
    home: JobsMarqueeViewTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsMarqueeView 用本地条目构建横向跑马灯，样式、方向和滚动模式由调用方配置。';

class JobsMarqueeViewTeachingDemo extends StatelessWidget {
  const JobsMarqueeViewTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    const samples = ['Flutter', 'Dart', 'Jobs'];
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsMarqueeView'),
        description: demoDescription,
      ),
      body: Center(
        child: SizedBox(
          width: scale.width(296),
          height: scale.height(70),
          child: JobsMarqueeView(
            key: const ValueKey('local-items'), // 标识滚动条目实例。
            itemCount: samples.length, // 本地条目的数量。
            itemBuilder: (context, index) => Center(
              child: Text(
                samples[index],
                style: AppTextStyles.sized(
                  fontSize: scale.font(18),
                ),
              ),
            ), // 按索引构建每个条目及其循环副本。
            itemExtent: scale.width(102), // 每个条目在滚动主轴方向上的尺寸。
            direction: AxisDirection.left, // 条目的滚动方向。
            mode: JobsMarqueeMode.continuous, // 连续、按间隔滚动或分页。
            speed: scale.width(42), // 连续和间隔模式下每秒移动的逻辑像素。
            interval: const Duration(
              seconds: 2,
            ), // 间隔或分页模式的停留时间。
            paused: false, // 暂停内部滚动。
            onItemChanged: null, // 当前条目索引变化时可选的回调。
          ),
        ),
      ),
    );
  }
}
