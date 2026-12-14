import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：将长方形内容裁成椭圆。椭圆大小默认刚好包在原始矩形内，也可以交给 clipper 计算裁剪范围。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ClipOval椭圆裁切/clip_oval_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ClipOval',
    home: ClipOvalTeachingDemo(),
  ),
);

const clipOvalDescription = '将长方形内容裁成椭圆。椭圆大小默认刚好包在原始矩形内，也可以交给 clipper 计算裁剪范围。';

class ClipOvalTeachingDemo extends StatelessWidget {
  const ClipOvalTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ClipOval'),
        description: clipOvalDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ClipOval(
            key: const ValueKey('clip-oval-example'), // 组件身份。
            clipper: null, // 可自定义外接矩形，空值按子组件大小计算。
            clipBehavior: Clip.antiAlias, // 平滑椭圆边缘。
            child: SizedBox(
              // 被裁剪成椭圆轮廓的子组件。
              width: scale.width(170),
              height: scale.height(92),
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
