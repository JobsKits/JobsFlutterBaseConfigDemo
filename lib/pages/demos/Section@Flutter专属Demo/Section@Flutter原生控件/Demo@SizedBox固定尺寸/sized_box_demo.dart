import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：给一个色块设置明确的宽高。把子组件去掉，可以用同样的写法留下固定间距。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@SizedBox固定尺寸/sized_box_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'SizedBox',
    home: SizedBoxTeachingDemo(),
  ),
);

const sizedBoxDescription = '给一个色块设置明确的宽高。把子组件去掉，可以用同样的写法留下固定间距。';

class SizedBoxTeachingDemo extends StatelessWidget {
  const SizedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('SizedBox'),
        description: sizedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            key: const ValueKey('sized-box-example'), // 组件身份。
            width: scale.width(180), // 期望宽度。
            height: scale.height(96), // 期望高度。
            child: ColoredBox(
              color: colors.primary,
            ), // 受尺寸约束的子组件。
          ),
        ),
      ),
    );
  }
}
