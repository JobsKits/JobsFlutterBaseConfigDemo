import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@自定义浮层/JobsOverlay.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 JobsOverlay 从按钮挂载一层本地内容，关闭按钮移除浮层，离开示例也会释放浮层。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@本地浮层封装用法/JobsOverlay_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsOverlay',
    home: JobsOverlayTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsOverlay 从按钮挂载一层本地内容，关闭按钮移除浮层，离开示例也会释放浮层。';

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
