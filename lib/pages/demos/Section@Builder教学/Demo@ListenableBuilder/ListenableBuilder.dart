import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：监听文本控制器，输入时更新字数。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@ListenableBuilder/ListenableBuilder.dart'

const title = 'ListenableBuilder';
const description = '监听文本控制器，输入时更新字数。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: NotificationBuilderDemo(),
  ),
);

class NotificationBuilderDemo extends StatefulWidget {
  const NotificationBuilderDemo({super.key});

  @override
  State<NotificationBuilderDemo> createState() =>
      _NotificationBuilderDemoState();
}

class _NotificationBuilderDemoState extends State<NotificationBuilderDemo> {
  final _input = TextEditingController();

  @override
  void dispose() {
    // 控制器由页面创建，退出时释放。
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        TextField(controller: _input),
        ListenableBuilder(
          listenable: _input,
          // 控制器每次通知时执行回调。文本值仍从控制器读取。
          builder: (context, child) =>
              Text('字数：${_input.text.characters.length}'),
        ),
      ],
    ),
  );
}
