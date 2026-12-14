import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在同一个容器上叠加内外间距、背景装饰和前景边框。观察子内容如何对齐，以及哪些参数会一起决定边界。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Container容器装饰/container_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Container',
    home: ContainerTeachingDemo(),
  ),
);

const containerDescription = '在同一个容器上叠加内外间距、背景装饰和前景边框。观察子内容如何对齐，以及哪些参数会一起决定边界。';

class ContainerTeachingDemo extends StatelessWidget {
  const ContainerTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(scale.radius(16));
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Container'),
        description: containerDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            key: const ValueKey('container-example'), // 组件身份。
            alignment: Alignment.bottomRight, // 将子内容对齐到容器右下。
            padding: EdgeInsets.all(scale.radius(16)), // 子内容到容器内边缘的距离。
            color: null, // 简单背景色，和 decoration 二选一。
            isAntiAlias: true, // 直接绘制 color 时是否进行抗锯齿。
            decoration: DemoDecorations.withCorners(
              // 绘制于子内容背后的圆角和底色。
              color: colors.primaryContainer,
              corners: borderRadius,
            ),
            foregroundDecoration: DemoDecorations.outline(
              // 绘制于子内容前方的边框。
              corners: borderRadius,
              stroke: colors.outline,
              width: scale.radius(1),
            ),
            width: scale.width(188), // 容器的期望宽度。
            height: scale.height(104), // 容器的期望高度。
            constraints: BoxConstraints(
              maxWidth: scale.width(200),
            ), // 额外限制尺寸。
            margin: EdgeInsets.all(scale.radius(12)), // 容器外边缘到邻近内容的距离。
            transform: null, // 可在绘制阶段为整个容器提供矩阵变换。
            transformAlignment: Alignment.center, // 矩阵变换的基准对齐点。
            clipBehavior: Clip.antiAlias, // 根据装饰轮廓裁剪越界子内容。
            child: Text(
              // 容器承载的子组件。
              'Aa',
              style: AppTextStyles.text(
                color: colors.onPrimaryContainer,
                fontSize: scale.font(22),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
