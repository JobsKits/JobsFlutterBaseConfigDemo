// 独立运行：flutter run -t "lib/demos/Demo@本地浮层封装用法/JobsOverlay_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demos/Demo@自定义浮层/JobsOverlay.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription = '演示 JobsOverlay 从按钮挂载一层本地内容，关闭按钮移除浮层，离开示例也会释放浮层。';

void main() => runApp(
  const JobsDemoApp(title: 'JobsOverlay', home: JobsOverlayTeachingDemo()),
);

class JobsOverlayTeachingDemo extends StatelessWidget {
  const JobsOverlayTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsOverlay'),
        description: demoDescription,
      ),
      body: const Center(
        child: JobsOverlay(
          key: ValueKey('preview-overlay'), // 标识浮层触发控件实例。
        ),
      ),
    );
  }
}
