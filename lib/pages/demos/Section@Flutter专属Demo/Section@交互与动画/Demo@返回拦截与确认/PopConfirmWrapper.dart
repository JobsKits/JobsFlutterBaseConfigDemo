import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';

// 作用：为页面拦截返回动作并请求用户确认。

class PopConfirmWrapper extends StatelessWidget {
  final Widget child;
  final String confirmMessage;

  const PopConfirmWrapper({
    super.key,
    required this.child,
    this.confirmMessage = '你确定要离开此页面吗？',
  });

  @override
  Widget build(BuildContext context) {
    // PopScope 管理系统返回。canPop 决定是否允许返回，回调可读取这次是否已弹出。
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Future.microtask(() async {
            if (!context.mounted) return;
            final shouldPop = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const LegacyText('确认返回？'),
                content: LegacyText(confirmMessage),
                actions: [
                  TextButton(
                    // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
                    onPressed: () => Navigator.pop(context, false),
                    child: const LegacyText('取消'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const LegacyText('确定'),
                  ),
                ],
              ),
            );

            if (shouldPop == true && context.mounted) {
              Navigator.of(context).pop();
            }
          });
        }
      },
      child: child,
    );
  }
}
