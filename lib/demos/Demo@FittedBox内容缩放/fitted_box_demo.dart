// 独立运行：flutter run -t "lib/demos/Demo@FittedBox内容缩放/fitted_box_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

const fittedBoxDescription = '让一组文字按比例缩入目标区域，保持完整可见，并与区域右下角对齐。';

void main() => runApp(
  const JobsDemoApp(title: 'FittedBox', home: FittedBoxTeachingDemo()),
);

class FittedBoxTeachingDemo extends StatelessWidget {
  const FittedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('FittedBox'),
        description: fittedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(160),
            height: scale.height(80),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: FittedBox(
                key: const ValueKey('fitted-box-example'), // 组件身份。
                fit: BoxFit.scaleDown, // 空间不足才缩小，并保持原宽高比。
                alignment: Alignment.bottomRight, // 缩放后靠右下对齐。
                clipBehavior: Clip.hardEdge, // 裁剪越出组件绘制边界的内容。
                child: Text(
                  // 接受等比缩放的子组件。
                  'Aa Bb Cc',
                  style: TextStyle(fontSize: scale.font(52)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
