import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：让委托为一个子项给出约束和偏移。示例把固定大小的色块放到父区域的右下方。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CustomSingleChildLayout单子项布局代理/custom_single_child_layout_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CustomSingleChildLayout',
    home: CustomSingleChildLayoutTeachingDemo(),
  ),
);

const customSingleChildLayoutDescription =
    '让委托为一个子项给出约束和偏移。示例把固定大小的色块放到父区域的右下方。';

class CustomSingleChildLayoutTeachingDemo extends StatelessWidget {
  const CustomSingleChildLayoutTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CustomSingleChildLayout'),
        description: customSingleChildLayoutDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(208),
            height: scale.height(112),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: CustomSingleChildLayout(
                key: const ValueKey(
                  'custom-single-child-layout-example',
                ), // 组件身份。
                delegate: _CornerLayoutDelegate(
                  // 控制父区域大小、子组件约束和位置。
                  childSize: Size(
                    scale.width(64),
                    scale.height(42),
                  ),
                  inset: Offset(
                    scale.width(16),
                    scale.height(12),
                  ),
                ),
                child: ColoredBox(
                  color: colors.primary,
                ), // 交给委托布局的单个子组件。
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerLayoutDelegate extends SingleChildLayoutDelegate {
  const _CornerLayoutDelegate({
    required this.childSize,
    required this.inset,
  });

  final Size childSize;
  final Offset inset;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(childSize);

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    size.width - childSize.width - inset.dx,
    size.height - childSize.height - inset.dy,
  );

  @override
  bool shouldRelayout(_CornerLayoutDelegate oldDelegate) =>
      oldDelegate.childSize != childSize || oldDelegate.inset != inset;
}
