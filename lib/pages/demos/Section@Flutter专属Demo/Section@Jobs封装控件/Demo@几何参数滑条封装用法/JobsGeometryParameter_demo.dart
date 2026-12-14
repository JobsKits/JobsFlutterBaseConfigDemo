import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 JobsGeometryParameter 把本地参数值、范围和辅助标签传给滑条，观察等分刻度与可读数值。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@几何参数滑条封装用法/JobsGeometryParameter_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsGeometryParameter',
    home: JobsGeometryParameterTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsGeometryParameter 把本地参数值、范围和辅助标签传给滑条，观察等分刻度与可读数值。';

class JobsGeometryParameterTeachingDemo extends StatefulWidget {
  const JobsGeometryParameterTeachingDemo({super.key});

  @override
  State<JobsGeometryParameterTeachingDemo> createState() =>
      _JobsGeometryParameterTeachingDemoState();
}

class _JobsGeometryParameterTeachingDemoState
    extends State<JobsGeometryParameterTeachingDemo> {
  double _radius = 25;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsGeometryParameter'),
        description: demoDescription,
      ),
      body: Center(
        child: SizedBox(
          width: scale.width(290),
          child: JobsGeometryParameter(
            key: const ValueKey('radius'), // 标识参数滑条实例。
            label: 'Radius', // 滑条旁显示和辅助功能朗读的参数名称。
            value: _radius, // 当前滑块值。
            onChanged: (value) => setState(() => _radius = value), // 将新值回写本地状态。
            min: 10, // 允许的最小值。
            max: 50, // 允许的最大值。
            divisions: 8, // 将范围均分后的离散步数。
            valueLabel: '${_radius.round()} mm', // 覆盖默认数值文本并附单位。
          ),
        ),
      ),
    );
  }
}
