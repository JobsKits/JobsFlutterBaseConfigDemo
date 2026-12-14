import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：在 Row 内用 Expanded 将剩余宽度按 1 比 2 分给两个色块。分配到的空间会被子组件全部使用。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Expanded弹性撑满/expanded_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Expanded',
    home: ExpandedTeachingDemo(),
  ),
);

const expandedDescription =
    '在 Row 内用 Expanded 将剩余宽度按 1 比 2 分给两个色块。分配到的空间会被子组件全部使用。';

class ExpandedTeachingDemo extends StatelessWidget {
  const ExpandedTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Expanded'),
        description: expandedDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(240),
            height: scale.height(64),
            child: Row(
              spacing: scale.width(8),
              children: [
                Expanded(
                  key: const ValueKey('expanded-one'), // 组件身份。
                  flex: 1, // 获得剩余宽度的三分之一，并撑满这份宽度。
                  child: ColoredBox(
                    color: colors.secondary,
                  ), // 必须填满分配空间的子组件。
                ),
                Expanded(
                  key: const ValueKey('expanded-two'),
                  flex: 2,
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
