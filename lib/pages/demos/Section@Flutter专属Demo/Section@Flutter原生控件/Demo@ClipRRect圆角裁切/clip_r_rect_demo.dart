import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：将矩形色块裁成四角不同的圆角。clipper 可以接管轮廓，clipBehavior 决定边缘如何处理。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ClipRRect圆角裁切/clip_r_rect_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ClipRRect',
    home: ClipRRectTeachingDemo(),
  ),
);

const clipRRectDescription =
    '将矩形色块裁成四角不同的圆角。clipper 可以接管轮廓，clipBehavior 决定边缘如何处理。';

class ClipRRectTeachingDemo extends StatelessWidget {
  const ClipRRectTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ClipRRect'),
        description: clipRRectDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ClipRRect(
            key: const ValueKey('clip-rrect-example'), // 组件身份。
            borderRadius: BorderRadius.only(
              // 四个角使用不同半径。
              topLeft: Radius.circular(scale.radius(32)),
              bottomRight: Radius.circular(scale.radius(32)),
            ),
            clipper: null, // 可传自定义 RRect 裁剪器，取代默认轮廓。
            clipBehavior: Clip.antiAlias, // 抗锯齿使圆角边缘平滑。
            child: SizedBox(
              // 被限制绘制区域的子组件。
              width: scale.width(168),
              height: scale.height(104),
              child: ColoredBox(
                color: colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
