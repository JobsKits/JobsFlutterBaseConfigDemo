import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：播放或暂停一段来回循环的缩放动画。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@RepeatingAnimationBuilder/RepeatingAnimationBuilder.dart'

const title = 'RepeatingAnimationBuilder';
const description = '播放或暂停一段来回循环的缩放动画。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: LoopAnimationBuilderDemo(),
  ),
);

class LoopAnimationBuilderDemo extends StatefulWidget {
  const LoopAnimationBuilderDemo({super.key});

  @override
  State<LoopAnimationBuilderDemo> createState() =>
      _LoopAnimationBuilderDemoState();
}

class _LoopAnimationBuilderDemoState extends State<LoopAnimationBuilderDemo> {
  final _scale = Tween<double>(begin: 1, end: 1.3);
  bool _paused = true;

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        RepeatingAnimationBuilder<double>(
          animatable: _scale,
          duration: const Duration(milliseconds: 600),
          repeatMode: RepeatMode.reverse,
          paused: _paused,
          child: const Text('循环缩放'),
          // reverse 会在起点和终点间往返。回调收到这一帧的比例。
          builder: (context, value, child) => Transform.scale(
            scale: value,
            child: child,
          ),
        ),
        FilledButton(
          onPressed: () => setState(() => _paused = !_paused),
          child: Text(_paused ? '播放循环' : '暂停循环'),
        ),
      ],
    ),
  );
}
