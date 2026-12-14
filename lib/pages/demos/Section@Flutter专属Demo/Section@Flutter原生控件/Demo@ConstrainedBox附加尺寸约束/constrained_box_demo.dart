import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：给偏小的色块追加最小和最大宽高。优先满足父级约束，再在允许的范围内应用这些边界。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ConstrainedBox附加尺寸约束/constrained_box_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ConstrainedBox',
    home: ConstrainedBoxTeachingDemo(),
  ),
);

const constrainedBoxDescription = '给偏小的色块追加最小和最大宽高。优先满足父级约束，再在允许的范围内应用这些边界。';

class ConstrainedBoxTeachingDemo extends StatelessWidget {
  const ConstrainedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ConstrainedBox'),
        description: constrainedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            key: const ValueKey('constrained-box-example'), // 组件身份。
            constraints: BoxConstraints(
              // 为子组件追加允许的尺寸区间。
              minWidth: scale.width(132),
              maxWidth: scale.width(200),
              minHeight: scale.height(60),
              maxHeight: scale.height(104),
            ),
            child: SizedBox(
              // 这个尺寸请求会被提升到最小限制。
              width: scale.width(28),
              height: scale.height(28),
              child: ColoredBox(
                color: colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
