import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：比较外层的背景和中间色块的距离。四个方向可以独立设置，随设备比例缩放。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Padding内边距/padding_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Padding',
    home: PaddingTeachingDemo(),
  ),
);

const paddingDescription = '比较外层的背景和中间色块的距离。四个方向可以独立设置，随设备比例缩放。';

class PaddingTeachingDemo extends StatelessWidget {
  const PaddingTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Padding'),
        description: paddingDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Padding(
              key: const ValueKey('padding-example'), // 组件身份。
              padding: EdgeInsets.fromLTRB(
                // 依次设置左、上、右、下的内边距。
                scale.width(24),
                scale.height(12),
                scale.width(48),
                scale.height(32),
              ),
              child: SizedBox(
                // 被内边距包围的子组件。
                width: scale.width(82),
                height: scale.height(54),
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
