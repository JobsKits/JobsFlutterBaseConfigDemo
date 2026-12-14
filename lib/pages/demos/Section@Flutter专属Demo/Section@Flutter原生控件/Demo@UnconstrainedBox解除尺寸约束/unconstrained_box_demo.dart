import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：给子组件解除水平方向的紧约束，保留纵向限制。背景显示父级边界，可以比较父子实际宽度。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@UnconstrainedBox解除尺寸约束/unconstrained_box_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'UnconstrainedBox',
    home: UnconstrainedBoxTeachingDemo(),
  ),
);

const unconstrainedBoxDescription =
    '给子组件解除水平方向的紧约束，保留纵向限制。背景显示父级边界，可以比较父子实际宽度。';

class UnconstrainedBoxTeachingDemo extends StatelessWidget {
  const UnconstrainedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('UnconstrainedBox'),
        description: unconstrainedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(208),
            height: scale.height(84),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: UnconstrainedBox(
                key: const ValueKey('unconstrained-box-example'), // 组件身份。
                textDirection: Directionality.of(context), // 为逻辑对齐坐标确定文字方向。
                alignment: Alignment.centerRight, // 子组件重新放回原区域时的对齐位置。
                constrainedAxis: Axis.vertical, // 仍保留父级提供的纵向限制。
                clipBehavior: Clip.hardEdge, // 裁剪越出父区域的绘制。
                child: SizedBox(
                  // 接收修改后约束的子组件。
                  width: scale.width(80),
                  height: scale.height(52),
                  child: ColoredBox(
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
