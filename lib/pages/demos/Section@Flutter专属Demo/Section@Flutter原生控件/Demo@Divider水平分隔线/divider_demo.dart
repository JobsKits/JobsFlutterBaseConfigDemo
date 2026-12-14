import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：在一块固定宽度画布内绘制单条分隔线。height 控制占位高度，thickness 控制线条本身的宽度。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Divider水平分隔线/divider_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Divider',
    home: DividerTeachingDemo(),
  ),
);

const dividerDescription =
    '在一块固定宽度画布内绘制单条分隔线。height 控制占位高度，thickness 控制线条本身的宽度。';

class DividerTeachingDemo extends StatelessWidget {
  const DividerTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Divider'),
        description: dividerDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(240),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: Divider(
                key: const ValueKey('divider-example'), // 组件身份。
                height: scale.height(40), // 包含线上下留白的组件高度。
                thickness: scale.height(4), // 分隔线绘制的笔画粗细。
                indent: scale.width(20), // 分隔线左侧留白。
                endIndent: scale.width(32), // 分隔线右侧留白。
                color: colors.outline, // 分隔线笔画颜色。
                radius: BorderRadius.circular(scale.radius(2)), // 分隔线端点的圆角。
              ),
            ),
          ),
        ),
      ),
    );
  }
}
