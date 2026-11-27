// 独立运行：flutter run -t "lib/demos/Demo@AspectRatio固定宽高比/aspect_ratio_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

const aspectRatioDescription =
    '给定宽度后由 AspectRatio 求出高度。示例色块以 16:9 绘制，尺寸仍受外层约束。';

void main() => runApp(
  const JobsDemoApp(title: 'AspectRatio', home: AspectRatioTeachingDemo()),
);

class AspectRatioTeachingDemo extends StatelessWidget {
  const AspectRatioTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('AspectRatio'),
        description: aspectRatioDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(228),
            child: AspectRatio(
              key: const ValueKey('aspect-ratio-example'), // 组件身份。
              aspectRatio: 16 / 9, // 宽度除以高度得到的比值。
              child: ColoredBox(color: colors.primary), // 接收求解后尺寸的子组件。
            ),
          ),
        ),
      ),
    );
  }
}
