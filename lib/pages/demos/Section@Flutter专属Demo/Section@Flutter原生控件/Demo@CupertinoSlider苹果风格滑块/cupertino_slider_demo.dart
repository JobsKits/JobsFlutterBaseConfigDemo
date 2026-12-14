import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSlider;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：拖动 iOS 风格滑块，将本地数值分段调整为 0 至 100。滑块条和滑钮的颜色均来自当前主题。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CupertinoSlider苹果风格滑块/cupertino_slider_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CupertinoSlider',
    home: CupertinoSliderTeachingDemo(),
  ),
);

const cupertinoSliderDescription =
    '拖动 iOS 风格滑块，将本地数值分段调整为 0 至 100。滑块条和滑钮的颜色均来自当前主题。';

class CupertinoSliderTeachingDemo extends StatefulWidget {
  const CupertinoSliderTeachingDemo({super.key});

  @override
  State<CupertinoSliderTeachingDemo> createState() =>
      _CupertinoSliderTeachingDemoState();
}

class _CupertinoSliderTeachingDemoState
    extends State<CupertinoSliderTeachingDemo> {
  double amount = 40;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CupertinoSlider'),
        description: cupertinoSliderDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(256),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${amount.round()}%',
                  style: AppTextStyles.sized(
                    fontSize: scale.font(20),
                  ),
                ),
                CupertinoSlider(
                  key: const ValueKey('cupertino-slider-example'), // 组件身份。
                  value: amount, // 滑钮对应的当前值。
                  onChanged: (value) =>
                      setState(() => amount = value), // 拖动时更新本地状态。
                  onChangeStart: null, // 开始拖动时可记录初始值。
                  onChangeEnd: null, // 松手后可读取最终值。
                  min: 0, // 可选范围的下限。
                  max: 100, // 可选范围的上限。
                  divisions: 10, // 将范围分为十份等长区间。
                  activeColor: colors.primary, // 已选范围的轨道颜色。
                  thumbColor: colors.primary, // 能拖动的滑钮颜色。
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
