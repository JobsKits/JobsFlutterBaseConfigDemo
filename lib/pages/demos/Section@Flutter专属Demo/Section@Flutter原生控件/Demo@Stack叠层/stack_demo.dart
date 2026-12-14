import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：三个色块依声明顺序叠放。使用同一个对齐锚点，仍可通过不同大小看出绘制层次。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Stack叠层/stack_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Stack',
    home: StackTeachingDemo(),
  ),
);

const stackDescription = '三个色块依声明顺序叠放。使用同一个对齐锚点，仍可通过不同大小看出绘制层次。';

class StackTeachingDemo extends StatelessWidget {
  const StackTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Stack'),
        description: stackDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Stack(
            key: const ValueKey('stack-example'), // 组件身份。
            alignment: AlignmentDirectional.bottomEnd, // 对齐未被各边完全定位的子项。
            textDirection: Directionality.of(context), // 解析逻辑方向中的 start 和 end。
            fit: StackFit.loose, // 未定位的子项保留自身尺寸的选择空间。
            clipBehavior: Clip.hardEdge, // 越出叠层边界的内容按硬边裁切。
            children: [
              // 后面的子组件画在前面的组件上方。
              for (final (size, color) in [
                (156, colors.surfaceContainerHighest),
                (112, colors.secondary),
                (64, colors.primary),
              ])
                SizedBox.square(
                  dimension: scale.radius(size),
                  child: ColoredBox(
                    color: color,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
