import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：尝试第二种主题切换流程，观察主题设置与页面更新。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@主题切换示例二/Theme2.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '主题切换示例二',
);

const demoDescription = '尝试第二种主题切换流程，观察主题设置与页面更新。';

/// 动态切换主题（例如从亮模式切换到暗模式）
void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        title: 'Flutter Theme Demo',
        theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
        home: HomeScreen(
          isDarkMode: _isDarkMode,
          onThemeToggle: () {
            setState(() {
              _isDarkMode = !_isDarkMode;
            });
          },
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Home Screen'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LegacyText(
              'Hello, World!',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            SizedBox(
              height: demoScale.height(20),
            ),
            ElevatedButton(
              onPressed: onThemeToggle,
              child: const LegacyText('Toggle Theme'),
            ),
            SizedBox(
              height: demoScale.height(20),
            ),
            LegacyText(
              'Current Theme: ${isDarkMode ? "Dark" : "Light"}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Theme2',
);
