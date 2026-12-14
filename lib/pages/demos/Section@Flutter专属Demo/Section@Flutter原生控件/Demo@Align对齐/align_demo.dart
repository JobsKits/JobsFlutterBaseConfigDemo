import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：观察子组件在有色区域内偏向右下方。alignment 决定相对位置，两个尺寸系数决定对齐区域的期望大小。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Align对齐/align_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Align',
    home: AlignTeachingDemo(),
  ),
);

const alignDescription = '观察子组件在有色区域内偏向右下方。alignment 决定相对位置，两个尺寸系数决定对齐区域的期望大小。';

class AlignTeachingDemo extends StatelessWidget {
  const AlignTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Align'),
        description: alignDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Align(
              key: const ValueKey('align-example'), // 组件身份。
              alignment: const Alignment(0.7, 0.6), // 横、纵坐标从 -1 到 1 对应两端。
              widthFactor: 3, // 期望宽度为子组件的三倍。
              heightFactor: 2, // 期望高度为子组件的两倍。
              child: SizedBox(
                // 被定位的子组件。
                width: scale.width(72),
                height: scale.height(64),
                child: ColoredBox(
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
