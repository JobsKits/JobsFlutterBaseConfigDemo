import 'dart:async';

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：发送多次事件并持续展示最新一项。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@StreamBuilder/StreamBuilder.dart'

const title = 'StreamBuilder';
const description = '发送多次事件并持续展示最新一项。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: EventStreamBuilderDemo(),
  ),
);

class EventStreamBuilderDemo extends StatefulWidget {
  const EventStreamBuilderDemo({super.key});

  @override
  State<EventStreamBuilderDemo> createState() => _EventStreamBuilderDemoState();
}

class _EventStreamBuilderDemoState extends State<EventStreamBuilderDemo> {
  final _events = StreamController<int>();
  int _next = 0;

  @override
  void dispose() {
    unawaited(_events.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        StreamBuilder<int>(
          stream: _events.stream,
          initialData: 0,
          // 控件负责订阅和解除订阅。快照表示当前最新的事件值。
          builder: (context, snapshot) => Text('当前事件：${snapshot.data}'),
        ),
        FilledButton(
          onPressed: () => _events.add(++_next),
          child: const Text('发送下一条'),
        ),
      ],
    ),
  );
}
