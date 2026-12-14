import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：从子组件的位置找到当前页面的 Scaffold，再打开底部面板。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@Builder/Builder.dart'

const title = 'Builder';
const description = '从子组件的位置找到当前页面的 Scaffold，再打开底部面板。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ContextBuilderDemo(),
  ),
);

class ContextBuilderDemo extends StatelessWidget {
  const ContextBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: Builder(
      // innerContext 位于 Scaffold 下方，可以沿组件树向上找到它。
      // 外层 build 的 context 位于这次创建的 Scaffold 上方。
      builder: (innerContext) => BuilderDemoControls(
        children: [
          FilledButton(
            onPressed: () {
              Scaffold.of(innerContext).showBottomSheet(
                (sheetContext) {
                  final scale = JobsDemoScale.of(sheetContext);
                  return Padding(
                    padding: EdgeInsets.all(scale.radius(20)),
                    child: const Text('已找到当前 Scaffold'),
                  );
                },
              );
            },
            child: const Text('打开底部面板'),
          ),
        ],
      ),
    ),
  );
}
