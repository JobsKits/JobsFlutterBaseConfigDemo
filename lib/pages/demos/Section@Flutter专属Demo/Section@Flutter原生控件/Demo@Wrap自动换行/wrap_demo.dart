import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：色块填满一行后会自动换行。spacing 管理行内间距，runSpacing 管理折行之间的间距。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Wrap自动换行/wrap_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Wrap',
    home: WrapTeachingDemo(),
  ),
);

const wrapDescription = '色块填满一行后会自动换行。spacing 管理行内间距，runSpacing 管理折行之间的间距。';

class WrapTeachingDemo extends StatelessWidget {
  const WrapTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Wrap'),
        description: wrapDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(236),
            child: Wrap(
              key: const ValueKey('wrap-example'), // 组件身份。
              direction: Axis.horizontal, // 沿横向排列，空间不足时换行。
              alignment: WrapAlignment.center, // 每一行内的主轴对齐方式。
              spacing: scale.width(8), // 同一行的相邻子项间距。
              runAlignment: WrapAlignment.center, // 各行整体在交叉轴的分布方式。
              runSpacing: scale.height(12), // 相邻两行的间距。
              crossAxisAlignment: WrapCrossAlignment.center, // 每行内部的纵向对齐方式。
              textDirection: Directionality.of(context), // 确定横向排列起点。
              verticalDirection: VerticalDirection.down, // 依次向下生成新行。
              clipBehavior: Clip.hardEdge, // 裁切越出组件边界的绘制。
              children: [
                // 等待换行布局的子组件。
                for (final width in [80, 108, 62, 92, 56])
                  SizedBox(
                    width: scale.width(width),
                    height: scale.height(40),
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
