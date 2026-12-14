import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：改变第一种示例的子视图层级，观察重叠区域谁显示在上方。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@视图层级调整示例一/main2.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '视图层级调整示例一',
);

const demoDescription = '改变第一种示例的子视图层级，观察重叠区域谁显示在上方。';

void legacyOriginalMain() {
  legacyCaptureApp(
    LegacyAppBoundary(
      app: MaterialApp(
        home: const PageA(),
        routes: {
          '/pageA': (context) => const PageA(),
          '/pageB': (context) => const PageB(),
          '/pageC': (context) => const PageC(),
        },
      ),
    ),
  );
}

// PageA
class PageA extends StatelessWidget {
  const PageA({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Page A'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/pageB');
          },
          child: const LegacyText('Go to Page B'),
        ),
      ),
    );
  }
}

// PageB
class PageB extends StatelessWidget {
  const PageB({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Page B'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/pageC');
          },
          child: const LegacyText('Go to Page C'),
        ),
      ),
    );
  }
}

// PageC
class PageC extends StatelessWidget {
  const PageC({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Page C'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // 将 PageA 置于顶层，并关闭所有其他页面
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/pageA',
              (route) => route.isFirst,
            );
          },
          child: const LegacyText('Go back to Page A'),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: '调整View层级顺序',
);
