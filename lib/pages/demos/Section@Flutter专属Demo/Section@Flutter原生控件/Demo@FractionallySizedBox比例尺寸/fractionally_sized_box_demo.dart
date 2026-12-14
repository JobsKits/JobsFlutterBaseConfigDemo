import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：在固定画布内按剩余空间的比例计算子组件宽高。对齐方式控制缩放后子组件留在哪个角落。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@FractionallySizedBox比例尺寸/fractionally_sized_box_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'FractionallySizedBox',
    home: FractionallySizedBoxTeachingDemo(),
  ),
);

const fractionallySizedBoxDescription =
    '在固定画布内按剩余空间的比例计算子组件宽高。对齐方式控制缩放后子组件留在哪个角落。';

class FractionallySizedBoxTeachingDemo extends StatelessWidget {
  const FractionallySizedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('FractionallySizedBox'),
        description: fractionallySizedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(210),
            height: scale.height(140),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: FractionallySizedBox(
                key: const ValueKey('fractionally-sized-box-example'), // 组件身份。
                alignment: Alignment.bottomRight, // 将比例子区域靠到右下角。
                widthFactor: 0.65, // 子组件宽度为可用宽度的 65%。
                heightFactor: 0.5, // 子组件高度为可用高度的 50%。
                child: ColoredBox(
                  color: colors.primary,
                ), // 按比例约束的子组件。
              ),
            ),
          ),
        ),
      ),
    );
  }
}
