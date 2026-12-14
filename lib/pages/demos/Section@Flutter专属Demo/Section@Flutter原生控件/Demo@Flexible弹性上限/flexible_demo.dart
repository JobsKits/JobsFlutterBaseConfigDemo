import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：让两个色块获得相同的可用宽度。loose 允许第一个色块保持自身宽度，tight 要求第二个色块占满。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Flexible弹性上限/flexible_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Flexible',
    home: FlexibleTeachingDemo(),
  ),
);

const flexibleDescription =
    '让两个色块获得相同的可用宽度。loose 允许第一个色块保持自身宽度，tight 要求第二个色块占满。';

class FlexibleTeachingDemo extends StatelessWidget {
  const FlexibleTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Flexible'),
        description: flexibleDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(240),
            height: scale.height(64),
            child: Row(
              spacing: scale.width(8),
              children: [
                Flexible(
                  key: const ValueKey('flexible-loose'), // 组件身份。
                  flex: 1, // 分配剩余宽度的比例。
                  fit: FlexFit.loose, // 容许子组件采用小于分配额度的尺寸。
                  child: SizedBox(
                    // 接收弹性约束的子组件。
                    width: scale.width(42),
                    child: ColoredBox(
                      color: colors.secondary,
                    ),
                  ),
                ),
                Flexible(
                  key: const ValueKey('flexible-tight'),
                  flex: 1,
                  fit: FlexFit.tight,
                  child: ColoredBox(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
