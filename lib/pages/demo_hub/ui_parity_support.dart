import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:material_ui/material_ui.dart';
import 'ui_parity_strings.dart';

// 作用：提供界面功能对照目录条目共用的页面容器和文案接入。

void uiNotice(BuildContext context, String key) => ScaffoldMessenger.of(context)
    .showSnackBar(
      SnackBar(
        content: Text(uiTr(context, key)),
      ),
    );
Widget uiEmpty(BuildContext context, VoidCallback reload) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.inbox_outlined,
        size: JobsDemoScale.of(context).radius(48),
      ),
      SizedBox(
        height: JobsDemoScale.of(context).height(16),
      ),
      Text(uiTr(context, '暂无数据')),
      SizedBox(
        height: JobsDemoScale.of(context).height(16),
      ),
      FilledButton(
        onPressed: reload,
        child: Text(uiTr(context, '重新加载')),
      ),
    ],
  ),
);
Future<String?> uiInput(
  BuildContext context,
  String title, {
  String initial = '',
}) async {
  final input = TextEditingController(
    text: initial,
  );
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTr(context, title)),
      content: TextField(
        controller: input,
        autofocus: true,
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(uiTr(context, '取消')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, input.text),
          child: Text(uiTr(context, '确认')),
        ),
      ],
    ),
  );
  // Dialog reverse transition may still own the field until the next frame.
  await Future<void>.delayed(
    const Duration(
      milliseconds: 350,
    ),
  );
  input.dispose();
  return result;
}
