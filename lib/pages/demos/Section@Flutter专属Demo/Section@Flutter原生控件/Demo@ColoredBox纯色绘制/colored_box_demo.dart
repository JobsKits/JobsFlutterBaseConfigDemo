import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：用最精简的控件绘制矩形背景，子组件的尺寸决定绘制面积。切换主题可以比较同一语义色的明暗取值。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ColoredBox纯色绘制/colored_box_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ColoredBox',
    home: ColoredBoxTeachingDemo(),
  ),
);

const coloredBoxDescription = '用最精简的控件绘制矩形背景，子组件的尺寸决定绘制面积。切换主题可以比较同一语义色的明暗取值。';

class ColoredBoxTeachingDemo extends StatelessWidget {
  const ColoredBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ColoredBox'),
        description: coloredBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ColoredBox(
            key: const ValueKey('colored-box-example'), // 组件身份。
            color: colors.primaryContainer, // 填充整个绘制区域的颜色。
            isAntiAlias: true, // 边缘绘制时是否使用抗锯齿。
            child: SizedBox(
              // 决定背景范围的子组件。
              width: scale.width(148),
              height: scale.height(76),
            ),
          ),
        ),
      ),
    );
  }
}
