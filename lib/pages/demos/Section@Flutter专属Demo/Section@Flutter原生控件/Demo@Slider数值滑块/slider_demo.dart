import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：滑动设置 0 到 100 的本地数值，每次增减 10。数值标签、备用轨道和读屏格式分别通过属性设置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Slider数值滑块/slider_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Slider',
    home: SliderTeachingDemo(),
  ),
);

const sliderDescription = '滑动设置 0 到 100 的本地数值，每次增减 10。数值标签、备用轨道和读屏格式分别通过属性设置。';

class SliderTeachingDemo extends StatefulWidget {
  const SliderTeachingDemo({super.key});

  @override
  State<SliderTeachingDemo> createState() => _SliderTeachingDemoState();
}

class _SliderTeachingDemoState extends State<SliderTeachingDemo> {
  double amount = 40;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Slider'),
        description: sliderDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(288),
            // adaptive 没有 padding 参数。Material 轨道从局部主题读取边距，
            // iOS 使用 CupertinoSlider 的轨道，保留范围、分段和当前值。
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                padding: EdgeInsets.symmetric(
                  horizontal: scale.width(20),
                ),
              ),
              child: Slider.adaptive(
                key: const ValueKey('slider-example'), // 组件身份。
                value: amount, // 滑钮当前代表的数值。
                secondaryTrackValue: 80, // 用第二种颜色表示的参考轨道终点。
                onChanged: (value) =>
                    setState(() => amount = value), // 滑动时保存并显示新值。
                onChangeStart: null, // 开始交互时可记录初始值。
                onChangeEnd: null, // 完成选择时可提交最终值。
                min: 0, // 可选最小数值。
                max: 100, // 可选最大数值。
                divisions: 10, // 将连续范围分成十个等长区间。
                label: '${amount.round()}%', // 操作滑钮时显示的标签。
                activeColor: colors.primary, // 当前值以前的轨道颜色。
                inactiveColor: colors.surfaceContainerHighest, // 未选中轨道底色。
                secondaryActiveColor: colors.tertiary, // 参考值轨道颜色。
                thumbColor: colors.primary, // 可拖动滑钮的颜色。
                overlayColor: WidgetStatePropertyAll(
                  colors.primary.withValues(
                    alpha: 0.12,
                  ),
                ), // 交互覆盖色。
                mouseCursor: SystemMouseCursors.click, // 不同状态下的指针。
                semanticFormatterCallback: (value) =>
                    '${value.round()}%', // 读屏时按百分比报告。
                focusNode: null, // 可由外部控制键盘焦点。
                autofocus: false, // 进入页面时不自动获得焦点。
                allowedInteraction:
                    SliderInteraction.tapAndSlide, // 点击或拖动均可修改值。
                showValueIndicator: ShowValueIndicator.onDrag, // 拖动时显示数值标签。
                // year2023 已弃用，外观应通过 SliderThemeData 单项设置。
              ),
            ),
          ),
        ),
      ),
    );
  }
}
