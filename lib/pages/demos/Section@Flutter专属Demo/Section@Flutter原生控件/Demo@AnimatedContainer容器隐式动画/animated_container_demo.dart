import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击色块的 A/B 按钮，观察尺寸、底色、圆角和对齐如何自动过渡。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@AnimatedContainer容器隐式动画/animated_container_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'AnimatedContainer',
    home: AnimatedContainerTeachingDemo(),
  ),
);

const animatedContainerDescription =
    '点击色块的 A/B 按钮，观察尺寸、底色、圆角和对齐如何自动过渡。状态只保存目标值，动画由 Flutter 驱动。';

class AnimatedContainerTeachingDemo extends StatefulWidget {
  const AnimatedContainerTeachingDemo({super.key});

  @override
  State<AnimatedContainerTeachingDemo> createState() =>
      _AnimatedContainerTeachingDemoState();
}

class _AnimatedContainerTeachingDemoState
    extends State<AnimatedContainerTeachingDemo> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('AnimatedContainer'),
        description: animatedContainerDescription,
      ),
      body: SafeArea(
        child: Center(
          child: AnimatedContainer(
            key: const ValueKey('animated-container-example'), // 组件身份。
            alignment: expanded
                ? Alignment.bottomRight
                : Alignment.center, // 子项随目标对齐变化。
            padding: EdgeInsets.all(scale.radius(8)), // 容器的内边距。
            color: null, // 简单背景色，与 decoration 不能同时使用。
            decoration: DemoDecorations.rounded(
              // 背景色和圆角会随状态过渡。
              color: expanded
                  ? colors.secondaryContainer
                  : colors.primaryContainer,
              radius: scale.radius(expanded ? 24 : 10),
            ),
            foregroundDecoration: null, // 可叠加正在动画的前景边框。
            width: scale.width(expanded ? 226 : 122), // 动画目标宽度。
            height: scale.height(expanded ? 156 : 88), // 动画目标高度。
            constraints: null, // 可进一步约束动画目标尺寸。
            margin: EdgeInsets.all(scale.radius(16)), // 不随本次切换变化的外边距。
            transform: null, // 可通过矩阵改变绘制位置或方向。
            transformAlignment: Alignment.center, // 应用变换时的参考点。
            clipBehavior: Clip.antiAlias, // 按背景装饰的外形裁剪子组件。
            curve: Curves.easeInOut, // 使起止速度平滑过渡。
            duration: const Duration(
              milliseconds: 360,
            ), // 一次过渡的时长。
            onEnd: null, // 动画到达目标后可执行回调。
            child: TextButton(
              // 容器承载的本地交互内容。
              onPressed: () => setState(() => expanded = !expanded),
              style: TextButton.styleFrom(
                foregroundColor: expanded
                    ? colors.onSecondaryContainer
                    : colors.onPrimaryContainer,
                textStyle: AppTextStyles.sized(
                  fontSize: scale.font(18),
                ),
              ),
              child: Text(expanded ? 'B' : 'A'),
            ),
          ),
        ),
      ),
    );
  }
}
