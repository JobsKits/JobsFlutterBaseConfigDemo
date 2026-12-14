import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：在一块标出范围的画布内观察居中。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Center居中/center_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Center',
    home: CenterTeachingDemo(),
  ),
);

const centerDescription =
    '在一块标出范围的画布内观察居中。widthFactor 和 heightFactor 改变 Center 的期望尺寸，实际尺寸仍受父级约束。';

class CenterTeachingDemo extends StatelessWidget {
  const CenterTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Center'),
        description: centerDescription,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.center,
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Center(
              key: const ValueKey('center-example'), // 组件身份。
              widthFactor: 2, // 期望宽度为子组件的两倍。
              heightFactor: 2, // 期望高度为子组件的两倍。
              child: SizedBox(
                // 被居中的子组件。
                width: scale.width(76),
                height: scale.height(48),
                child: ColoredBox(
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
