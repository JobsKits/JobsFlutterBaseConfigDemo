import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：用 FlowDelegate 在绘制阶段把同尺寸色块逐个偏移。重绘时可只更新位置。子项不必为每次位移重新布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Flow流式绘制代理/flow_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Flow',
    home: FlowTeachingDemo(),
  ),
);

const flowDescription =
    '用 FlowDelegate 在绘制阶段把同尺寸色块逐个偏移。重绘时可只更新位置；子项不必为每次位移重新布局。';

class FlowTeachingDemo extends StatelessWidget {
  const FlowTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Flow'),
        description: flowDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(232),
            height: scale.height(132),
            child: Flow(
              key: const ValueKey('flow-example'), // 组件身份。
              delegate: _StairFlowDelegate(
                // 决定各子项尺寸约束以及绘制位置。
                side: scale.radius(44),
                step: Offset(
                  scale.width(52),
                  scale.height(22),
                ),
              ),
              clipBehavior: Clip.hardEdge, // 裁切越过 Flow 区域的绘制。
              children: [
                // 委托按下标逐一绘制的子项。
                for (final color in [
                  colors.primary,
                  colors.secondary,
                  colors.tertiary,
                  colors.outline,
                ])
                  ColoredBox(
                    color: color,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StairFlowDelegate extends FlowDelegate {
  const _StairFlowDelegate({
    required this.side,
    required this.step,
  });

  final double side;
  final Offset step;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    return BoxConstraints.tight(Size.square(side));
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    for (var index = 0; index < context.childCount; index++) {
      context.paintChild(
        index,
        transform: Matrix4.translationValues(
          step.dx * index,
          step.dy * index,
          0,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_StairFlowDelegate oldDelegate) =>
      oldDelegate.step != step;

  @override
  bool shouldRelayout(_StairFlowDelegate oldDelegate) =>
      oldDelegate.side != side;
}
