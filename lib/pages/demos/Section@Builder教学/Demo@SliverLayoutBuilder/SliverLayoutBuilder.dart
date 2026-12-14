import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：在自定义滚动区读取 Sliver 的尺寸与滚动约束。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@SliverLayoutBuilder/SliverLayoutBuilder.dart'

const title = 'SliverLayoutBuilder';
const description = '在自定义滚动区读取 Sliver 的尺寸与滚动约束。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: SliverConstraintsBuilderDemo(),
  ),
);

class SliverConstraintsBuilderDemo extends StatelessWidget {
  const SliverConstraintsBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: CustomScrollView(
      slivers: [
        SliverLayoutBuilder(
          // 竖向滚动时 crossAxisExtent 就是可用宽度。
          // 回调返回 sliver，普通 Text 需要由 SliverToBoxAdapter 包起来。
          builder: (context, constraints) => SliverToBoxAdapter(
            child: Text('Sliver 可用宽度：${constraints.crossAxisExtent.round()}'),
          ),
        ),
      ],
    ),
  );
}
