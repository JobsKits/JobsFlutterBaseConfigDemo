import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：在对话框里维护一个计数值，观察局部刷新。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@StatefulBuilder/StatefulBuilder.dart'

const title = 'StatefulBuilder';
const description = '在对话框里维护一个计数值，观察局部刷新。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: LocalStateBuilderDemo(),
  ),
);

class LocalStateBuilderDemo extends StatelessWidget {
  const LocalStateBuilderDemo({super.key});

  void _open(BuildContext context) {
    // 一次打开对话框对应一份 count，放在 builder 外才能跨重建保留。
    int count = 0;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          content: Text('计数：$count'),
          actions: [
            TextButton(
              // 回调提供的 setState 只让这块对话框重新构建。
              onPressed: () => setDialogState(() => count++),
              child: const Text('加一'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        FilledButton(
          onPressed: () => _open(context),
          child: const Text('打开计数对话框'),
        ),
      ],
    ),
  );
}
