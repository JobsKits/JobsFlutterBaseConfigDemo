import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：监听 ValueNotifier 的计数，直接从构建回调接收新值。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@ValueListenableBuilder/ValueListenableBuilder.dart'

const title = 'ValueListenableBuilder';
const description = '监听 ValueNotifier 的计数，直接从构建回调接收新值。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: CurrentValueBuilderDemo(),
  ),
);

class CurrentValueBuilderDemo extends StatefulWidget {
  const CurrentValueBuilderDemo({super.key});

  @override
  State<CurrentValueBuilderDemo> createState() =>
      _CurrentValueBuilderDemoState();
}

class _CurrentValueBuilderDemoState extends State<CurrentValueBuilderDemo> {
  final _count = ValueNotifier<int>(0);

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        ValueListenableBuilder<int>(
          valueListenable: _count,
          child: const Text('计数：'),
          // value 是最新的值。固定的标签经 child 传入，可重复使用。
          builder: (context, value, child) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [child!, Text('$value')],
          ),
        ),
        FilledButton(
          onPressed: () => _count.value++,
          child: const Text('加一'),
        ),
      ],
    ),
  );
}
