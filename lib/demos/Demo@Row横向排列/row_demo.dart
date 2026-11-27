// 独立运行：flutter run -t "lib/demos/Demo@Row横向排列/row_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

const rowDescription = '观察三个数字沿水平方向排列，同时按文字基线对齐。改变主轴分布、子项间距和方向就能得到不同排列。';

void main() => runApp(const JobsDemoApp(title: 'Row', home: RowTeachingDemo()));

class RowTeachingDemo extends StatelessWidget {
  const RowTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Row'),
        description: rowDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Row(
            key: const ValueKey('row-example'), // 组件身份。
            mainAxisAlignment: MainAxisAlignment.center, // 横向整体居中。
            mainAxisSize: MainAxisSize.max, // 横向使用父级允许的最大宽度。
            crossAxisAlignment: CrossAxisAlignment.baseline, // 纵向按文字基线对齐。
            textDirection: Directionality.of(context), // 控制横向起点和排列顺序。
            verticalDirection: VerticalDirection.down, // 纵向起点从上到下。
            textBaseline: TextBaseline.alphabetic, // 用字母基线进行对齐。
            spacing: scale.width(12), // 相邻子项的最小横向间距。
            children: [
              // 按列表顺序布局的子组件。
              for (final size in [24, 40, 56])
                Text('$size', style: TextStyle(fontSize: scale.font(size))),
            ],
          ),
        ),
      ),
    );
  }
}
