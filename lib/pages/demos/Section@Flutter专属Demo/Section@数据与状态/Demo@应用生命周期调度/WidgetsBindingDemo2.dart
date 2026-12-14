import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：观察应用生命周期变化及与页面调度相关的行为。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@应用生命周期调度/WidgetsBindingDemo2.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '应用生命周期调度',
);

const demoDescription = '观察应用生命周期变化及与页面调度相关的行为。';

void legacyOriginalMain() {
  // 初始化 Flutter 绑定。启动前需要访问原生插件或平台通道时，应先调用它。
  WidgetsFlutterBinding.ensureInitialized();
  // addObserver 把观察者注册到 Flutter 绑定。随页面创建的观察者应在 dispose 注销。
  WidgetsBinding.instance.addObserver(MyAppLifecycleObserver());
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        home: Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('Lifecycle Management'),
          ),
          body: const Center(
            child: LegacyText('Check the console for lifecycle events'),
          ),
        ),
      ),
    );
  }
}

class MyAppLifecycleObserver extends WidgetsBindingObserver {
  // Flutter 根据原生应用状态调用这里，例如应用进入后台后又回到前台。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    legacyDebugPrint('App lifecycle state changed to $state');
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'WidgetsBindingDemo2',
);
