// 独立运行：flutter run -t "lib/demos/Demo@DecoratedBox背景装饰/decorated_box_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

const decoratedBoxDescription =
    '用同一个绘制控件同时配置底色、圆角和边框。position 决定装饰画在子内容的前方还是后方。';

void main() => runApp(
  const JobsDemoApp(title: 'DecoratedBox', home: DecoratedBoxTeachingDemo()),
);

class DecoratedBoxTeachingDemo extends StatelessWidget {
  const DecoratedBoxTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('DecoratedBox'),
        description: decoratedBoxDescription,
      ),
      body: SafeArea(
        child: Center(
          child: DecoratedBox(
            key: const ValueKey('decorated-box-example'), // 组件身份。
            decoration: BoxDecoration(
              // 将背景形状、底色和边框放入同一份装饰说明。
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(scale.radius(20)),
              border: Border.all(color: colors.outline, width: scale.radius(2)),
            ),
            position: DecorationPosition.background, // 在子组件背后画装饰。
            child: SizedBox(
              // 决定装饰绘制范围的子组件。
              width: scale.width(168),
              height: scale.height(90),
            ),
          ),
        ),
      ),
    );
  }
}
