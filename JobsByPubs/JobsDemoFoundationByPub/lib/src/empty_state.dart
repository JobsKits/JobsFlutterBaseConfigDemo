import 'package:material_ui/material_ui.dart';
import 'demo_scale.dart';
import 'demo_strings.dart';

// 作用：显示 Demo 的空列表和无内容提示。

class JobsEmptyState extends StatelessWidget {
  const JobsEmptyState({
    super.key,
    required this.title,
    this.message,
    this.action,
    required this.onReload,
  });
  final String title;
  final String? message;
  final Widget? action;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth.isFinite ? constraints.maxWidth : 0,
            minHeight: constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 0,
          ),
          child: Padding(
            padding: EdgeInsets.all(scale.radius(28)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: scale.radius(52),
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(
                  height: scale.height(16),
                ),
                Text(
                  tr(context, title),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (message != null) ...[
                  SizedBox(
                    height: scale.height(8),
                  ),
                  Text(
                    tr(
                      context,
                      message!,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                SizedBox(
                  height: scale.height(20),
                ),
                if (action != null) ...[
                  action!,
                  SizedBox(
                    height: scale.height(8),
                  ),
                ],
                FilledButton.icon(
                  onPressed: onReload,
                  icon: const Icon(Icons.refresh),
                  label: Text(tr(context, '重新加载')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
