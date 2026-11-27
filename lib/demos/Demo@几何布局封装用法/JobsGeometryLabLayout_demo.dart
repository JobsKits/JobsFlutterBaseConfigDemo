// 独立运行：flutter run -t "lib/demos/Demo@几何布局封装用法/JobsGeometryLabLayout_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription =
    '演示 JobsGeometryLabLayout 为画布及控制区提供响应式布局，宽窗口分列，窄窗口纵向滚动。';

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsGeometryLabLayout',
    home: JobsGeometryLabLayoutTeachingDemo(),
  ),
);

class JobsGeometryLabLayoutTeachingDemo extends StatelessWidget {
  const JobsGeometryLabLayoutTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsGeometryLabLayout'),
        description: demoDescription,
      ),
      body: JobsGeometryLabLayout(
        key: const ValueKey('geometry-layout'), // 标识几何布局实例。
        canvas: Center(
          child: Icon(
            Icons.change_history,
            color: colors.primary,
            size: scale.radius(70),
          ),
        ), // 放在画布区域中的任意本地 Widget。
        controls: [
          Text(
            'Triangle',
            style: TextStyle(fontSize: scale.font(18), color: colors.onSurface),
          ),
          Text(
            '3 sides',
            style: TextStyle(
              fontSize: scale.font(15),
              color: colors.onSurfaceVariant,
            ),
          ),
        ], // 放在控制区中的本地控件列表。
      ),
    );
  }
}
