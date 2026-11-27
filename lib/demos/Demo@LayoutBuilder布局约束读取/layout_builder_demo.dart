// 独立运行：flutter run -t "lib/demos/Demo@LayoutBuilder布局约束读取/layout_builder_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

const layoutBuilderDescription =
    '改变窗口宽度，观察页面按照父级最大宽度调整两块内容的排列方向。builder 在约束变化时重新构建。';

void main() => runApp(
  const JobsDemoApp(title: 'LayoutBuilder', home: LayoutBuilderTeachingDemo()),
);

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
                      child: ColoredBox(color: color),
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
