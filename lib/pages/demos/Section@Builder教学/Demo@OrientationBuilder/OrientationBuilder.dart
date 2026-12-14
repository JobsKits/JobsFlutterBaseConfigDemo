import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：比较局部容器宽高，观察布局方向与屏幕方向可以不同。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@OrientationBuilder/OrientationBuilder.dart'

const title = 'OrientationBuilder';
const description = '比较局部容器宽高，观察布局方向与屏幕方向可以不同。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ParentOrientationBuilderDemo(),
  ),
);

class ParentOrientationBuilderDemo extends StatefulWidget {
  const ParentOrientationBuilderDemo({super.key});

  @override
  State<ParentOrientationBuilderDemo> createState() =>
      _ParentOrientationBuilderDemoState();
}

class _ParentOrientationBuilderDemoState
    extends State<ParentOrientationBuilderDemo> {
  bool _wide = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return BuilderDemoFrame(
      title: title,
      description: description,
      child: BuilderDemoControls(
        children: [
          SizedBox(
            width: scale.width(_wide ? 220 : 120),
            height: scale.width(_wide ? 120 : 220),
            child: OrientationBuilder(
              // orientation 取决于父容器的可用宽高。宽高变化时重新计算。
              builder: (context, orientation) => Center(
                child: Text(
                  orientation == Orientation.landscape ? '容器：横向' : '容器：纵向',
                ),
              ),
            ),
          ),
          FilledButton(
            onPressed: () => setState(() => _wide = !_wide),
            child: const Text('交换容器宽高'),
          ),
        ],
      ),
    );
  }
}
