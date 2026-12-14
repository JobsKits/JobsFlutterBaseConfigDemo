// Match the Material API exported by the existing demo foundation.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import '../../../../demo_hub/workflow_strings.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：提供「工作流共用」的 WorkflowShell 界面与交互。

class WorkflowShell extends StatelessWidget {
  const WorkflowShell({
    super.key,
    required this.title,
    required this.online,
    required this.busy,
    required this.onRefresh,
    required this.body,
  });
  final String title;
  final bool online, busy;
  final VoidCallback? onRefresh;
  final Widget body;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: Text(workflowTr(context, title)),
      actions: [
        IconButton(
          tooltip: workflowTr(context, '刷新'),
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          if (busy && ModalRoute.of(context)?.isCurrent != false)
            LinearProgressIndicator(
              minHeight: JobsDemoScale.of(context).height(2),
            ),
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            padding: EdgeInsets.symmetric(
              horizontal: JobsDemoScale.of(context).width(20),
              vertical: JobsDemoScale.of(context).height(8),
            ),
            child: Row(
              children: [
                Icon(
                  online ? Icons.cloud_done_outlined : Icons.science_outlined,
                  size: JobsDemoScale.of(context).radius(18),
                ),
                SizedBox(
                  width: JobsDemoScale.of(context).width(8),
                ),
                Expanded(
                  child: Text(
                    workflowTr(
                      context,
                      online ? '服务端已同步' : '本地演示数据',
                    ),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: body,
          ),
        ],
      ),
    ),
  );
}

class WorkflowEmpty extends StatelessWidget {
  const WorkflowEmpty({
    super.key,
    required this.onReload,
    this.message = '暂无结果',
  });
  final VoidCallback onReload;
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: JobsDemoScale.of(context).radius(44),
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(12),
          ),
          Text(
            workflowTr(context, message),
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(8),
          ),
          Text(
            workflowTr(context, '更改筛选或重新加载'),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(16),
          ),
          OutlinedButton.icon(
            onPressed: onReload,
            icon: const Icon(Icons.refresh),
            label: Text(workflowTr(context, '重新加载')),
          ),
        ],
      ),
    ),
  );
}

Future<bool> workflowConfirm(
  BuildContext context,
  String title,
  String body,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(workflowTr(context, title)),
        content: Text(body),
        actions: [
          TextButton(
            // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
            onPressed: () => Navigator.pop(context, false),
            child: Text(workflowTr(context, '取消')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(workflowTr(context, '确认')),
          ),
        ],
      ),
    ) ??
    false;
