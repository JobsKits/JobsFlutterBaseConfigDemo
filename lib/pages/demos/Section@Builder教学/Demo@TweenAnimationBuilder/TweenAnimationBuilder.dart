import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：改变目标比例，观察从当前画面平滑过渡到新比例。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@TweenAnimationBuilder/TweenAnimationBuilder.dart'

const title = 'TweenAnimationBuilder';
const description = '改变目标比例，观察从当前画面平滑过渡到新比例。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: TargetTweenBuilderDemo(),
  ),
);

class TargetTweenBuilderDemo extends StatefulWidget {
  const TargetTweenBuilderDemo({super.key});

  @override
  State<TargetTweenBuilderDemo> createState() => _TargetTweenBuilderDemoState();
}

class _TargetTweenBuilderDemoState extends State<TargetTweenBuilderDemo> {
  bool _large = false;

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 1, end: _large ? 1.4 : 1),
          duration: const Duration(milliseconds: 400),
          child: const Text('比例变化'),
          // value 是正在过渡的比例。控件会管理动画控制器。
          builder: (context, value, child) => Transform.scale(
            scale: value,
            child: child,
          ),
        ),
        FilledButton(
          onPressed: () => setState(() => _large = !_large),
          child: const Text('切换目标比例'),
        ),
      ],
    ),
  );
}
