import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：在当前主题下显示一个 Material 矢量图标。可变字体参数只有在使用支持对应轴的图标字体时才会改变外观。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Icon图标/icon_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Icon',
    home: IconTeachingDemo(),
  ),
);

const iconDescription =
    '在当前主题下显示一个 Material 矢量图标。可变字体参数只有在使用支持对应轴的图标字体时才会改变外观。';

class IconTeachingDemo extends StatelessWidget {
  const IconTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Icon'),
        description: iconDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Icon(
            Icons.star_rounded, // 图标数据来自已打包的 MaterialIcons 字体。
            key: const ValueKey('icon-example'), // 组件身份。
            size: scale.radius(72), // 图标绘制尺寸。
            fill: 1, // 可变图标字体的填充轴，范围为 0 到 1。
            weight: 500, // 可变图标字体的粗细轴。
            grade: 0, // 可变图标字体的轮廓粗细增量。
            opticalSize: 48, // 可变图标字体为指定视觉尺寸调整造型。
            color: colors.primary, // 前景颜色情况随主题改变。
            shadows: [
              Shadow(
                color: colors.shadow,
                blurRadius: scale.radius(2),
              ),
            ], // 图标阴影。
            semanticLabel: '★', // 读屏使用的图标名称。
            textDirection: Directionality.of(context), // 解析可镜像图标的方向。
            applyTextScaling: true, // 让图标跟随系统字号缩放。
            blendMode: BlendMode.srcOver, // 图标颜色和底层画面的合成方式。
            fontWeight: FontWeight.normal, // 字体中图标字形的字重。
          ),
        ),
      ),
    );
  }
}
