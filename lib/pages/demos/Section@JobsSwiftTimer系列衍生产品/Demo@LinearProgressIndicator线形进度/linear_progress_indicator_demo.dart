import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：对比固定进度和未知进度。前者按比例填充轨道，后者通过持续动画表示任务正在进行。
// 独立运行：flutter run -t "lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@LinearProgressIndicator线形进度/linear_progress_indicator_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'LinearProgressIndicator',
    home: LinearProgressIndicatorTeachingDemo(),
  ),
);

const linearProgressIndicatorDescription =
    '对比固定进度和未知进度。前者按比例填充轨道，后者通过持续动画表示任务正在进行。';

class LinearProgressIndicatorTeachingDemo extends StatelessWidget {
  const LinearProgressIndicatorTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('LinearProgressIndicator'),
        description: linearProgressIndicatorDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(230),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: scale.height(24),
              children: [
                LinearProgressIndicator(
                  key: const ValueKey('linear-progress-example'), // 组件身份。
                  value: 0.63, // 0 到 1 之间表示已完成比例，null 表示未知。
                  backgroundColor:
                      colors.surfaceContainerHighest, // 未填充区域的轨道颜色。
                  color: colors.primary, // 没有 valueColor 时使用的填充色。
                  valueColor: null, // 可提供 Animation<Color?> 让颜色跟随动画变化。
                  minHeight: scale.height(8), // 进度条的最小高度。
                  semanticsLabel: 'LinearProgressIndicator', // 读屏名称。
                  semanticsValue: '63%', // 读屏描述的当前进度。
                  borderRadius: BorderRadius.circular(
                    scale.radius(5),
                  ), // 进度条端部圆角。
                  stopIndicatorColor: colors.primary, // 末端标记的颜色。
                  stopIndicatorRadius: scale.radius(2), // 末端标记的圆角半径。
                  trackGap: scale.width(4), // 填充条与其余轨道之间的距离。
                  // year2023 已弃用，外观应通过 ProgressIndicatorThemeData 设置。
                  controller: null, // 未知进度时可提供外部动画控制器。
                ),
                LinearProgressIndicator(
                  minHeight: scale.height(8),
                  semanticsLabel: 'LinearProgressIndicator',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
