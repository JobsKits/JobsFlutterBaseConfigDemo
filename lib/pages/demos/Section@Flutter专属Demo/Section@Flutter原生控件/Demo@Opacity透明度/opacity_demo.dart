import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：在同一底色上比较半透明色块和原始色块。透明度只影响绘制，完全透明的组件仍可能接收点击。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Opacity透明度/opacity_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Opacity',
    home: OpacityTeachingDemo(),
  ),
);

const opacityDescription = '在同一底色上比较半透明色块和原始色块。透明度只影响绘制，完全透明的组件仍可能接收点击。';

class OpacityTeachingDemo extends StatelessWidget {
  const OpacityTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final swatch = SizedBox.square(
      dimension: scale.radius(72),
      child: ColoredBox(
        color: colors.primary,
      ),
    );
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Opacity'),
        description: opacityDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: scale.width(16),
              children: [
                Opacity(
                  key: const ValueKey('opacity-example'), // 组件身份。
                  opacity: 0.45, // 绘制透明度，0 为全透明、1 为完全不透明。
                  alwaysIncludeSemantics: false, // 全透明时是否仍保留无障碍语义。
                  child: swatch, // 统一应用透明度的子组件。
                ),
                swatch,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
