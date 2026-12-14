import 'dart:math' as math;

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：监听 AnimationController，每帧用当前进度旋转同一个子组件。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@AnimatedBuilder/AnimatedBuilder.dart'

const title = 'AnimatedBuilder';
const description = '监听 AnimationController，每帧用当前进度旋转同一个子组件。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ControllerAnimationBuilderDemo(),
  ),
);

class ControllerAnimationBuilderDemo extends StatefulWidget {
  const ControllerAnimationBuilderDemo({super.key});

  @override
  State<ControllerAnimationBuilderDemo> createState() =>
      _ControllerAnimationBuilderDemoState();
}

class _ControllerAnimationBuilderDemoState
    extends State<ControllerAnimationBuilderDemo>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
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
        AnimatedBuilder(
          animation: _animation,
          child: const Text('旋转'),
          // 回调接收固定 child，动画值从 _animation.value 读取。
          builder: (context, child) => Transform.rotate(
            angle: _animation.value * math.pi / 2,
            child: child,
          ),
        ),
        FilledButton(
          onPressed: () => _animation.forward(from: 0),
          child: const Text('播放动画'),
        ),
      ],
    ),
  );
}
