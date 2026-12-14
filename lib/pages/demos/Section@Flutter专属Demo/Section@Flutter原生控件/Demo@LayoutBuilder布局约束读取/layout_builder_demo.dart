import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：改变窗口宽度，观察页面按照父级最大宽度调整两块内容的排列方向。builder 在约束变化时重新构建。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@LayoutBuilder布局约束读取/layout_builder_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'LayoutBuilder',
    home: LayoutBuilderTeachingDemo(),
  ),
);

const layoutBuilderDescription =
    '改变窗口宽度，观察页面按照父级最大宽度调整两块内容的排列方向。builder 在约束变化时重新构建。';

class LayoutBuilderTeachingDemo extends StatelessWidget {
  const LayoutBuilderTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('LayoutBuilder'),
        description: layoutBuilderDescription,
      ),
      body: SafeArea(
        // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
        child: LayoutBuilder(
          key: const ValueKey('layout-builder-example'), // 组件身份。
          builder: (context, constraints) {
            // 读取父组件实际传入的布局约束。
            return Center(
              child: Flex(
                direction: constraints.maxWidth >= scale.width(520)
                    ? Axis.horizontal
                    : Axis.vertical,
                mainAxisSize: MainAxisSize.min,
                spacing: scale.radius(12),
                children: [
                  for (final color in [colors.primary, colors.secondary])
                    SizedBox(
                      width: scale.width(96),
                      height: scale.height(58),
                      child: ColoredBox(
                        color: color,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
