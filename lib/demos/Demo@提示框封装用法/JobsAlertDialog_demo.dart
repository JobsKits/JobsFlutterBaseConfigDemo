// 独立运行：flutter run -t "lib/demos/Demo@提示框封装用法/JobsAlertDialog_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demos/Demo@自定义提示框/JobsAlertDialog.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription = '演示 JobsAlertDialog 的标题、正文、遮罩与按钮。点击完成会执行本地回调并关闭提示框。';

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsAlertDialog',
    home: JobsAlertDialogTeachingDemo(),
  ),
);

class JobsAlertDialogTeachingDemo extends StatelessWidget {
  const JobsAlertDialogTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsAlertDialog'),
        description: demoDescription,
      ),
      body: Center(
        child: FilledButton(
          onPressed: () => showDialog<void>(
            context: context,
            barrierDismissible: true, // 点击遮罩可以关闭，由弹窗路由实际执行。
            builder: (dialogContext) => JobsAlertDialog(
              key: const ValueKey('confirmation'), // 标识弹窗实例。
              autoDismiss: false, // 是否在等待期结束后自动关闭。
              autoDismissDuration: 2, // 自动关闭等待秒数，仅启用后生效。
              title: 'Local preview', // 纯文本标题。
              subtitle: 'Confirm the example action.', // 纯文本副标题。
              titleSubtitleSpacing: scale.height(8), // 标题与副标题之间的间距。
              titleTextStyle: TextStyle(
                color: colors.onSurface,
                fontSize: scale.font(20),
              ), // 纯文本标题样式。
              subtitleTextStyle: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: scale.font(14),
              ), // 纯文本副标题样式。
              titleRichText: null, // 非空时用富文本替代纯文本标题。
              subtitleRichText: null, // 非空时用富文本替代纯文本副标题。
              barrierDismissible: true, // 记录遮罩配置，直接构造时还须传给 showDialog。
              titleTextAlign: TextAlign.start, // 纯文本标题的对齐方式。
              subtitleTextAlign: TextAlign.start, // 纯文本副标题的对齐方式。
              actions: const [Text('Done')], // 按钮内容，顺序与动作回调对应。
              actionTextStyles: [
                TextStyle(color: colors.primary, fontSize: scale.font(14)),
              ], // 各按钮文字样式。
              actionCallbacks: [
                () {
                  if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                },
              ], // 按下完成后执行回调，回调自行关闭弹窗。
              backgroundColor: colors.surfaceContainerHigh, // 对话框的主题背景。
              contentPadding: EdgeInsets.all(scale.width(20)), // 内容区域内边距。
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(scale.radius(18)),
              ), // 弹窗轮廓。
            ),
          ),
          child: Text(
            'Open dialog',
            style: TextStyle(fontSize: scale.font(15)),
          ),
        ),
      ),
    );
  }
}
