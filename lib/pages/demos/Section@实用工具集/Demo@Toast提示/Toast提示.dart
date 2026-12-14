import 'dart:async';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察 Toast 的位置、样式、显示时长、撤销与提前关闭。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@Toast提示/Toast提示.dart"

void main() => runApp(
  const JobsDemoApp(
    home: ToastExamplesDemo(),
  ),
);

const toastDemoDescription = '观察 Toast 的位置、样式、显示时长、撤销与提前关闭。';

enum _ToastExample {
  normal('默认 Toast（“谢谢光临”）', '谢谢光临', 1000),
  duration(
    '时长2.5s / 底部偏移80',
    '操作成功',
    2500,
    bottom: 80,
  ),
  success('绿色圆角 Toast', '保存成功', 1400),
  undo('可点击 Toast（撤销）', '点我撤销', 3500),
  wide(
    '大 padding Toast',
    '大 padding',
    1500,
    padding: 32,
  ),
  manual(
    '手动提前关闭',
    '3秒后本该消失，但我会 1 秒提前关闭',
    3000,
  ),
  undone('已撤销', '已撤销', 1000);

  const _ToastExample(
    this.title,
    this.message,
    this.milliseconds, {
    this.bottom = 120,
    this.padding = 16,
  });

  final String title;
  final String message;
  final int milliseconds;
  final double bottom;
  final double padding;
}

class ToastExamplesDemo extends StatefulWidget {
  const ToastExamplesDemo({super.key});

  @override
  State<ToastExamplesDemo> createState() => _ToastExamplesDemoState();
}

class _ToastExamplesDemoState extends State<ToastExamplesDemo> {
  Timer? _dismissal;
  _ToastExample? _active;

  void _show(_ToastExample example) {
    _dismissal?.cancel();
    setState(() => _active = example);
    _dismissal = Timer(
      Duration(
        milliseconds: example == _ToastExample.manual
            ? 1000
            : example.milliseconds,
      ),
      () => setState(() => _active = null),
    );
  }

  @override
  void dispose() {
    _dismissal?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final toast = _active;
    final success = toast == _ToastExample.success;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Toast Demo'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              scale.width(24),
              scale.height(10),
              scale.width(24),
              0,
            ),
            children: [
              for (final example in _ToastExample.values.take(6))
                Padding(
                  padding: EdgeInsets.only(
                    bottom: scale.height(12),
                  ),
                  child: TextButton(
                    onPressed: () => _show(example),
                    child: Text(tr(context, example.title)),
                  ),
                ),
            ],
          ),
          if (toast != null)
            Positioned(
              left: scale.width(24),
              right: scale.width(24),
              bottom: scale.height(toast.bottom),
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: Material(
                    color: success
                        ? const Color(0xFF187847)
                        : colors.inverseSurface,
                    borderRadius: BorderRadius.circular(scale.radius(12)),
                    child: InkWell(
                      onTap: toast == _ToastExample.undo
                          ? () => _show(_ToastExample.undone)
                          : null,
                      borderRadius: BorderRadius.circular(scale.radius(12)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: scale.width(toast.padding),
                          vertical: scale.height(12),
                        ),
                        child: Text(
                          tr(context, toast.message),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.colored(
                            color: success
                                ? Colors.white
                                : colors.onInverseSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
