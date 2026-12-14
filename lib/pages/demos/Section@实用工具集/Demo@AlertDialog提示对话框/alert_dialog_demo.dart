import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击按钮推出一个本地提示框。示例逐项配置图标、标题、正文、按钮、边距和对齐，并保留小窗口内的滚动。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@AlertDialog提示对话框/alert_dialog_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'AlertDialog',
    home: AlertDialogTeachingDemo(),
  ),
);

const alertDialogDescription =
    '点击按钮推出一个本地提示框。示例逐项配置图标、标题、正文、按钮、边距和对齐，并保留小窗口内的滚动。';

class AlertDialogTeachingDemo extends StatelessWidget {
  const AlertDialogTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('AlertDialog'),
        description: alertDialogDescription,
      ),
      body: SafeArea(
        child: Center(
          child: FilledButton(
            // showDialog 创建独立的对话框路由。builder 收到对话框上下文，关闭后可返回选择结果。
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) {
                final colors = Theme.of(context).colorScheme;
                return AlertDialog(
                  key: const ValueKey('alert-dialog-example'), // 组件身份。
                  icon: Icon(
                    Icons.info_outline,
                    size: scale.radius(28),
                  ), // 对话框上方的图标。
                  iconPadding: EdgeInsets.only(
                    top: scale.height(20),
                  ), // 图标周围的内边距。
                  iconColor: colors.primary, // 图标采用主题前景色。
                  title: const Text('AlertDialog'), // 主标题。
                  titlePadding: EdgeInsets.all(scale.radius(16)), // 主标题周围的留白。
                  titleTextStyle: AppTextStyles.text(
                    // 主标题的字色、字号和字重。
                    color: colors.onSurface,
                    fontSize: scale.font(22),
                    fontWeight: FontWeight.w600,
                  ),
                  content: const Text('Flutter • Material'), // 本地正文。
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: scale.width(20),
                  ), // 正文左右留白。
                  contentTextStyle: AppTextStyles.text(
                    color: colors.onSurfaceVariant,
                    fontSize: scale.font(16),
                  ), // 正文样式。
                  actions: [
                    // 对话框底部的操作组件。
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        MaterialLocalizations.of(context).closeButtonLabel,
                        style: AppTextStyles.sized(
                          fontSize: scale.font(15),
                        ),
                      ),
                    ),
                  ],
                  actionsPadding: EdgeInsets.all(scale.radius(12)), // 操作区域外围留白。
                  actionsAlignment: MainAxisAlignment.end, // 操作按钮沿水平方向靠尾部。
                  actionsOverflowAlignment:
                      OverflowBarAlignment.end, // 折成一列后的按钮对齐。
                  actionsOverflowDirection:
                      VerticalDirection.down, // 折成一列后从上至下排列。
                  actionsOverflowButtonSpacing: scale.height(6), // 折列后的纵向按钮间距。
                  buttonPadding: EdgeInsets.all(
                    scale.radius(4),
                  ), // 每个操作按钮的外围留白。
                  backgroundColor: colors.surfaceContainerHigh, // 对话框底色。
                  elevation: scale.radius(6), // 对话框所在表面的高度。
                  shadowColor: colors.shadow, // 对话框投影颜色。
                  surfaceTintColor: colors.surfaceTint, // 随海拔叠加的表面色调。
                  semanticLabel: 'AlertDialog', // 读屏弹出时播报的名称。
                  insetPadding: EdgeInsets.all(
                    scale.radius(24),
                  ), // 对话框离屏幕边缘的最小距离。
                  clipBehavior: Clip.antiAlias, // 按圆角外形裁剪内容。
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(scale.radius(18)),
                  ), // 外轮廓。
                  alignment: Alignment.center, // 对话框位于屏幕中央。
                  constraints: BoxConstraints(
                    maxWidth: scale.width(420),
                  ), // 约束对话框宽度上限。
                  scrollable: true, // 高度不足时标题和正文可以滚动。
                );
              },
            ),
            child: Text(
              'AlertDialog',
              style: AppTextStyles.sized(
                fontSize: scale.font(16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
