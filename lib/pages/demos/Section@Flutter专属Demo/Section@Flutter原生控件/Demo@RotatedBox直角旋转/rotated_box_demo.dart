import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：将长条内容旋转一个直角。旋转会参与布局，外层可以看到宽高被交换后的尺寸。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@RotatedBox直角旋转/rotated_box_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'RotatedBox',
    home: RotatedBoxTeachingDemo(),
  ),
);

const rotatedBoxDescription = '将长条内容旋转一个直角。旋转会参与布局，外层可以看到宽高被交换后的尺寸。';

class RotatedBoxTeachingDemo extends StatelessWidget {
  const RotatedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('RotatedBox'),
        description: rotatedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: RotatedBox(
            key: const ValueKey('rotated-box-example'), // 组件身份。
            quarterTurns: 1, // 每一份代表顺时针旋转 90 度。
            child: SizedBox(
              // 先按原始方向布局，再旋转其布局范围。
              width: scale.width(156),
              height: scale.height(54),
              child: ColoredBox(
                color: colors.primaryContainer,
                child: Center(
                  child: Text(
                    '90°',
                    style: AppTextStyles.text(
                      color: colors.onPrimaryContainer,
                      fontSize: scale.font(24),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
