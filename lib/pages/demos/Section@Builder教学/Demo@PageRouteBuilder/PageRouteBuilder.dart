import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：分开定义目标页内容和路由过渡动画。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@PageRouteBuilder/PageRouteBuilder.dart'

const title = 'PageRouteBuilder';
const description = '分开定义目标页内容和路由过渡动画。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: RouteTransitionBuilderDemo(),
  ),
);

class RouteTransitionBuilderDemo extends StatelessWidget {
  const RouteTransitionBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        FilledButton(
          onPressed: () {
            Navigator.of(context).push<void>(
              PageRouteBuilder<void>(
                // pageBuilder 创建要打开的页面。
                pageBuilder: (context, animation, secondaryAnimation) =>
                    Scaffold(
                      appBar: AppBar(title: const Text('目标页')),
                      body: const Center(child: Text('路由内容')),
                    ),
                // child 就是上面创建的页面，animation 驱动本页进出。
                transitionsBuilder: (
                  context,
                  animation,
                  secondaryAnimation,
                  child,
                ) => FadeTransition(opacity: animation, child: child),
              ),
            );
          },
          child: const Text('打开目标页'),
        ),
      ],
    ),
  );
}
