import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsPointSphere 按立体投影布局本地标签，拖动调整观察方向，点击标签取得对应索引。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@标签球封装用法/JobsPointSphere_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsPointSphere',
    home: JobsPointSphereTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsPointSphere 按立体投影布局本地标签，拖动调整观察方向，点击标签取得对应索引。';

class JobsPointSphereTeachingDemo extends StatefulWidget {
  const JobsPointSphereTeachingDemo({super.key});

  @override
  State<JobsPointSphereTeachingDemo> createState() =>
      _JobsPointSphereTeachingDemoState();
}

class _JobsPointSphereTeachingDemoState
    extends State<JobsPointSphereTeachingDemo> {
  static const _labels = ['Dart', 'Swift', 'Kotlin', 'Rust', 'Go', 'C++'];
  String _selected = '—';

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsPointSphere'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: scale.width(284),
              child: JobsPointSphere(
                key: const ValueKey('language-tags'), // 标识标签球实例。
                labels: _labels, // 投影到球面上的本地标签列表。
                onSelected: (index) =>
                    setState(() => _selected = _labels[index]), // 点击后返回标签索引。
                autoRotate: false, // 为 true 时自动旋转，关闭后仍可拖动。
              ),
            ),
            Text(
              _selected,
              style: AppTextStyles.sized(
                fontSize: scale.font(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
