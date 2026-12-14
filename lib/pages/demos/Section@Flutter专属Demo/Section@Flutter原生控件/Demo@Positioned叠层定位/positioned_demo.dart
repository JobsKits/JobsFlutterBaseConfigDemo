import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：观察色块相对于 Stack 四边的位置。每个方向只能同时指定边距和尺寸三项中的两项。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Positioned叠层定位/positioned_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Positioned',
    home: PositionedTeachingDemo(),
  ),
);

const positionedDescription = '观察色块相对于 Stack 四边的位置。每个方向只能同时指定边距和尺寸三项中的两项。';

class PositionedTeachingDemo extends StatelessWidget {
  const PositionedTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Positioned'),
        description: positionedDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(212),
            height: scale.height(140),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: colors.surfaceContainerHighest,
                  ),
                ),
                Positioned(
                  key: const ValueKey('positioned-example'), // 组件身份。
                  left: scale.width(20), // 距离画布左边的间距。
                  top: null, // 距离顶部，可由 bottom 和 height 推导。
                  right: scale.width(42), // 距离右边，配合 left 推导宽度。
                  bottom: scale.height(18), // 距离底部的间距。
                  width: null, // 显式宽度，此处交给左右距离推导。
                  height: scale.height(54), // 子组件高度。
                  child: ColoredBox(
                    color: colors.primary,
                  ), // 受 Stack 定位的子组件。
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
