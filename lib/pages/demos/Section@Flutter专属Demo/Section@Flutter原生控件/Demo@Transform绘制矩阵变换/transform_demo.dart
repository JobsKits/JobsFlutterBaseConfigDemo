import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：观察倾斜色块怎样围绕左上方旋转。Transform 改变绘制和可选的命中计算，父组件仍按变换前的矩形布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Transform绘制矩阵变换/transform_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Transform',
    home: TransformTeachingDemo(),
  ),
);

const transformDescription =
    '观察倾斜色块怎样围绕左上方旋转。Transform 改变绘制和可选的命中计算，父组件仍按变换前的矩形布局。';

class TransformTeachingDemo extends StatelessWidget {
  const TransformTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Transform'),
        description: transformDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Transform(
              key: const ValueKey('transform-example'), // 组件身份。
              transform: Matrix4.rotationZ(-0.18), // 定义绘制阶段绕 Z 轴的旋转矩阵。
              origin: Offset(
                scale.width(12),
                scale.height(8),
              ), // 相对于对齐点附加的原点偏移。
              alignment: Alignment.topLeft, // 变换围绕子组件左上角应用。
              transformHitTests: true, // 将点按和手势的命中范围随矩阵变换。
              filterQuality: FilterQuality.medium, // 使用位图采样执行矩阵变换时的质量。
              child: SizedBox(
                // 按原始宽高参与布局的子组件。
                width: scale.width(156),
                height: scale.height(86),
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
