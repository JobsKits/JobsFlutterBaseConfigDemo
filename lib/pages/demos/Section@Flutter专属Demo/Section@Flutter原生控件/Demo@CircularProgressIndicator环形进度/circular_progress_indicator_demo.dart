import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：对比固定比例圆弧和未知进度转圈。修改线宽、线帽和轨道间隙，可以控制圆环的绘制。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CircularProgressIndicator环形进度/circular_progress_indicator_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CircularProgressIndicator',
    home: CircularProgressIndicatorTeachingDemo(),
  ),
);

const circularProgressIndicatorDescription =
    '对比固定比例圆弧和未知进度转圈。修改线宽、线帽和轨道间隙，可以控制圆环的绘制。';

class CircularProgressIndicatorTeachingDemo extends StatelessWidget {
  const CircularProgressIndicatorTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CircularProgressIndicator'),
        description: circularProgressIndicatorDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: scale.width(30),
            children: [
              CircularProgressIndicator(
                key: const ValueKey('circular-progress-example'), // 组件身份。
                value: 0.63, // 已完成比例，null 表示未知并循环动画。
                backgroundColor: colors.surfaceContainerHighest, // 圆环底部轨道颜色。
                color: colors.primary, // 没有 valueColor 时使用的进度色。
                valueColor: null, // 可通过动画值控制进度色。
                strokeWidth: scale.radius(6), // 圆弧笔画宽度。
                strokeAlign:
                    CircularProgressIndicator.strokeAlignCenter, // 笔画中心贴合圆周。
                semanticsLabel: tr(context, '环形进度'), // 读屏名称。
                semanticsValue: '63%', // 读屏报告的进度。
                strokeCap: StrokeCap.round, // 圆弧端部使用圆形线帽。
                constraints: BoxConstraints.tight(
                  Size.square(scale.radius(72)),
                ), // 圆环显示范围。
                trackGap: scale.radius(4), // 进度两端与底部轨道的间隙。
                // year2023 已弃用，外观应通过 ProgressIndicatorThemeData 设置。
                padding: EdgeInsets.all(scale.radius(4)), // 圆环与组件边缘的间距。
                controller: null, // 可为未知进度提供外部动画控制器。
              ),
              // 未知进度按平台显示转圈，左侧固定进度保留圆弧绘制参数。
              CircularProgressIndicator.adaptive(
                strokeWidth: scale.radius(4),
                constraints: BoxConstraints.tight(
                  Size.square(scale.radius(44)),
                ),
                semanticsLabel: tr(context, '环形进度'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
