import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：启动补间动画，观察起止值如何转换成逐帧的中间状态。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@补间动画/Tween.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '补间动画',
);

const demoDescription = '启动补间动画，观察起止值如何转换成逐帧的中间状态。';

void legacyOriginalMain() => legacyCaptureApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: const MaterialApp(
        home: TweenAnimationDemo(),
      ),
    );
  }
}

class TweenAnimationDemo extends StatefulWidget {
  const TweenAnimationDemo({super.key});

  @override
  State<TweenAnimationDemo> createState() => _TweenAnimationDemoState();
}

class _TweenAnimationDemoState extends State<TweenAnimationDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation; // 动画对象

  @override
  void initState() {
    super.initState();

    // 1️⃣ 初始化控制器（持续2秒）
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        seconds: 10,
      ),
    );

    // 2️⃣ 设置从 0 → 0.9 的动画过程
    _animation =
        Tween<double>(
          begin: 0.0,
          end: 0.9,
        ).animate(_controller)..addListener(() {
          setState(() {
            // 每一帧都会触发刷新，使用 _animation.value
          });
        });

    // 3️⃣ 启动动画
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose(); // 防止内存泄露
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Tween 动画示例'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LegacyText('当前值：${(_animation.value * 100).toStringAsFixed(0)}%'),
            SizedBox(
              height: demoScale.height(20),
            ),
            LinearProgressIndicator(
              value: _animation.value,
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const TweenAnimationDemo();
