import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：分别拖动两个滑钮选择上下限。区间值保存在页面中，并在拖动时通过本地标签显示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@RangeSlider区间滑块/range_slider_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'RangeSlider',
    home: RangeSliderTeachingDemo(),
  ),
);

const rangeSliderDescription = '分别拖动两个滑钮选择上下限。区间值保存在页面中，并在拖动时通过本地标签显示。';

class RangeSliderTeachingDemo extends StatefulWidget {
  const RangeSliderTeachingDemo({super.key});

  @override
  State<RangeSliderTeachingDemo> createState() =>
      _RangeSliderTeachingDemoState();
}

class _RangeSliderTeachingDemoState extends State<RangeSliderTeachingDemo> {
  RangeValues range = const RangeValues(20, 70);

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('RangeSlider'),
        description: rangeSliderDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(288),
            child: RangeSlider(
              key: const ValueKey('range-slider-example'), // 组件身份。
              values: range, // 当前区间的起点和终点。
              onChanged: (value) =>
                  setState(() => range = value), // 持续写回拖动后的区间。
              onChangeStart: null, // 开始拖动时可读取原区间。
              onChangeEnd: null, // 完成拖动时可接收最终区间。
              min: 0, // 两个滑钮可选择的下限。
              max: 100, // 两个滑钮可选择的上限。
              divisions: 10, // 整条轨道的等长区间个数。
              labels: RangeLabels(
                '${range.start.round()}%',
                '${range.end.round()}%',
              ), // 两个滑钮的提示。
              activeColor: colors.primary, // 已选中区间的轨道颜色。
              inactiveColor: colors.surfaceContainerHighest, // 区间之外的轨道颜色。
              overlayColor: WidgetStatePropertyAll(
                colors.primary.withValues(
                  alpha: 0.12,
                ),
              ), // 交互覆盖色。
              mouseCursor: const WidgetStatePropertyAll(
                SystemMouseCursors.click,
              ), // 可随状态变化的指针。
              semanticFormatterCallback: (value) =>
                  '${value.round()}%', // 读屏时的数值格式。
              padding: EdgeInsets.symmetric(
                horizontal: scale.width(20),
              ), // 组件边缘到轨道的间距。
              // year2023 已弃用，外观应通过 SliderThemeData 单项设置。
            ),
          ),
        ),
      ),
    );
  }
}
