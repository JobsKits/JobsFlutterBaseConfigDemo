import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击按钮切换同一色块的透明度，观察透明度按给定时长平滑变化。透明度变化不改变下面的布局位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@AnimatedOpacity淡入淡出/animated_opacity_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'AnimatedOpacity',
    home: AnimatedOpacityTeachingDemo(),
  ),
);

const animatedOpacityDescription =
    '点击按钮切换同一色块的透明度，观察透明度按给定时长平滑变化。透明度变化不改变下面的布局位置。';

class AnimatedOpacityTeachingDemo extends StatefulWidget {
  const AnimatedOpacityTeachingDemo({super.key});

  @override
  State<AnimatedOpacityTeachingDemo> createState() =>
      _AnimatedOpacityTeachingDemoState();
}

class _AnimatedOpacityTeachingDemoState
    extends State<AnimatedOpacityTeachingDemo> {
  bool visible = true;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('AnimatedOpacity'),
        description: animatedOpacityDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: scale.height(16),
            children: [
              AnimatedOpacity(
                key: const ValueKey('animated-opacity-example'), // 组件身份。
                opacity: visible ? 1 : 0.18, // 为隐式动画指定目标透明度。
                curve: Curves.easeInOut, // 动画插值的速度曲线。
                duration: const Duration(
                  milliseconds: 420,
                ), // 一次变化的时长。
                onEnd: null, // 可监听结束时机。
                alwaysIncludeSemantics: false, // 完全透明时不会强制保留语义。
                child: SizedBox(
                  // 随透明度变化绘制的子组件。
                  width: scale.width(136),
                  height: scale.height(78),
                  child: ColoredBox(
                    color: colors.primary,
                  ),
                ),
              ),
              FilledButton(
                onPressed: () => setState(() => visible = !visible),
                child: Text(
                  visible ? '100%' : '18%',
                  style: AppTextStyles.sized(
                    fontSize: scale.font(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
