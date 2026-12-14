import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsScrollingText 在文字超过可用宽度时自动滚动，短文本直接显示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@单行文字滚动封装用法/JobsScrollingText_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsScrollingText',
    home: JobsScrollingTextTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsScrollingText 在文字超过可用宽度时自动滚动，短文本直接显示。';

class JobsScrollingTextTeachingDemo extends StatelessWidget {
  const JobsScrollingTextTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsScrollingText'),
        description: demoDescription,
      ),
      body: Center(
        child: SizedBox(
          width: scale.width(240),
          height: scale.height(44),
          child: JobsScrollingText(
            key: const ValueKey('long-headline'), // 标识滚动文字实例。
            text: 'Flutter · Design system · Widget library · Local samples', // 需要展示的本地文本。
            style: AppTextStyles.text(
              fontSize: scale.font(18),
              color: colors.onSurface,
            ), // 文字大小与主题颜色。
            speed: scale.width(42), // 每秒移动的逻辑像素。
            spacing: scale.width(38), // 循环副本之间的水平距离。
            pingPong: false, // 为 true 时来回滚动；为 false 时同向循环。
            paused: false, // 暂停滚动位置更新。
          ),
        ),
      ),
    );
  }
}
