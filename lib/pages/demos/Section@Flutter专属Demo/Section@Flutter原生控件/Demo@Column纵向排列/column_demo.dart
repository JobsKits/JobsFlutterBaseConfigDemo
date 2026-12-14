import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：观察两个不同宽度的色块沿纵向排成一列。主轴决定上下排列，交叉轴决定左右对齐。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Column纵向排列/column_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Column',
    home: ColumnTeachingDemo(),
  ),
);

const columnDescription = '观察两个不同宽度的色块沿纵向排成一列。主轴决定上下排列，交叉轴决定左右对齐。';

class ColumnTeachingDemo extends StatelessWidget {
  const ColumnTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Column'),
        description: columnDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            key: const ValueKey('column-example'), // 组件身份。
            mainAxisAlignment: MainAxisAlignment.center, // 沿纵向整体居中。
            mainAxisSize: MainAxisSize.min, // 高度收拢到子项和间距。
            crossAxisAlignment: CrossAxisAlignment.start, // 沿横向起始边对齐。
            textDirection: Directionality.of(context), // 确定横向的起始边。
            verticalDirection: VerticalDirection.down, // 从上向下排列。
            textBaseline: null, // 基线对齐时才需要文字基线。
            spacing: scale.height(12), // 相邻子项的纵向间距。
            children: [
              // 按列表顺序布局的子组件。
              for (final width in [72, 120])
                SizedBox(
                  width: scale.width(width),
                  height: scale.height(34),
                  child: ColoredBox(
                    color: colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
