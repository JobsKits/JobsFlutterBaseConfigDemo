import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：为同一个组件设置不同的进入与退出动画。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@DualTransitionBuilder/DualTransitionBuilder.dart'

const title = 'DualTransitionBuilder';
const description = '为同一个组件设置不同的进入与退出动画。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: EnterExitBuilderDemo(),
  ),
);

class EnterExitBuilderDemo extends StatefulWidget {
  const EnterExitBuilderDemo({super.key});

  @override
  State<EnterExitBuilderDemo> createState() => _EnterExitBuilderDemoState();
}

class _EnterExitBuilderDemoState extends State<EnterExitBuilderDemo>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        DualTransitionBuilder(
          animation: _animation,
          // 正播的进度从 0 到 1，本例由透明变为可见。
          forwardBuilder: (context, progress, child) => FadeTransition(
            opacity: progress,
            child: child,
          ),
          // 倒播传来的进度也从 0 到 1，本例由原位向右滑出并淡出。
          reverseBuilder: (context, progress, child) => SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(0.5, 0),
            ).animate(progress),
            child: FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0).animate(progress),
              child: child,
            ),
          ),
          child: const Text('进入或退出的内容'),
        ),
        Wrap(
          spacing: JobsDemoScale.of(context).width(8),
          children: [
            FilledButton(
              onPressed: () => _animation.forward(),
              child: const Text('进入'),
            ),
            OutlinedButton(
              onPressed: () => _animation.reverse(),
              child: const Text('退出'),
            ),
          ],
        ),
      ],
    ),
  );
}
