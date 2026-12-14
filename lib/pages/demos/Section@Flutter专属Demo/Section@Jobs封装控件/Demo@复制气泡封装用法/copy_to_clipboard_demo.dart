import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../../Section@交互与动画/Demo@复制文字气泡提示/JobsCopyTips.dart';

// 作用：CopyToClipboardWidget 将输入文字写入系统剪贴板。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@复制气泡封装用法/copy_to_clipboard_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CopyToClipboardWidget',
    home: CopyToClipboardTeachingDemo(),
  ),
);

const demoDescription =
    'CopyToClipboardWidget 将输入文字写入系统剪贴板。两种按钮分别展示上、下箭头，提示约两秒后消失。';

class CopyToClipboardTeachingDemo extends StatelessWidget {
  const CopyToClipboardTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CopyToClipboardWidget'),
        description: demoDescription,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: scale.width(16),
          ),
          child: const CopyToClipboardWidget(
            key: ValueKey('clipboard-example'), // 标识输入与复制气泡的 Widget 实例。
          ),
        ),
      ),
    );
  }
}
