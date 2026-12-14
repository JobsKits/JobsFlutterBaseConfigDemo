import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：模拟一次异步读取，分别观察等待、完成和失败。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@FutureBuilder/FutureBuilder.dart'

const title = 'FutureBuilder';
const description = '模拟一次异步读取，分别观察等待、完成和失败。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: RequestResultBuilderDemo(),
  ),
);

class RequestResultBuilderDemo extends StatefulWidget {
  const RequestResultBuilderDemo({super.key});

  @override
  State<RequestResultBuilderDemo> createState() =>
      _RequestResultBuilderDemoState();
}

class _RequestResultBuilderDemoState extends State<RequestResultBuilderDemo> {
  Future<String>? _request;

  void _load({required bool fail}) {
    // 只在按钮触发时创建 Future，父组件重建时复用同一次任务。
    setState(() {
      _request = Future<String>.delayed(const Duration(milliseconds: 500), () {
        if (fail) {
          throw StateError('示例读取失败');
        }
        return '示例读取成功';
      });
    });
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        FutureBuilder<String>(
          future: _request,
          builder: (context, snapshot) {
            // snapshot 带来任务状态、结果或错误。先检查状态，再读取结果。
            if (_request == null) {
              return const Text('尚未读取');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('正在读取');
            }
            if (snapshot.hasError) {
              return const Text('示例读取失败');
            }
            return Text(snapshot.data ?? '无结果');
          },
        ),
        Wrap(
          spacing: JobsDemoScale.of(context).width(8),
          children: [
            FilledButton(
              onPressed: () => _load(fail: false),
              child: const Text('模拟成功'),
            ),
            OutlinedButton(
              onPressed: () => _load(fail: true),
              child: const Text('模拟失败'),
            ),
          ],
        ),
      ],
    ),
  );
}
