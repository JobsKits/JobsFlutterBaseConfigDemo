import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用 ChangeNotifier 与 Provider 在计数变化后更新订阅显示。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@Provider/Demo@Provider通知与计数/ProviderDemo1.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'Provider通知与计数',
);

const demoDescription = '用 ChangeNotifier 与 Provider 在计数变化后更新订阅显示。';

// 创建一个 CounterModel 类，表示计数器的状态
class CounterModel extends ChangeNotifier {
  int _count = 0;
  int get count => _count;
  // 增加计数器的方法
  void increment() {
    _count++;
    notifyListeners(); // 通知监听器状态已更改
  }
}

void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    // create 创建计数模型并把它共享给下面的界面。Provider 离开组件树时会释放该模型。
    return ChangeNotifierProvider(
      create: (context) => CounterModel(),
      child: LegacyAppBoundary(
        app: const MaterialApp(
          title: 'Provider Demo',
          home: MyHomePage(),
        ),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Provider Demo'),
      ),
      body: Center(
        // Consumer 读取上方提供的模型。notifyListeners 调用后，这里的 builder 会重新执行。
        child: Consumer<CounterModel>(
          builder:
              (
                context,
                counter,
                child,
              ) => LegacyText(
                'Count: ${counter.count}',
                style: AppTextStyles.sized(
                  fontSize: demoScale.font(24),
                ),
              ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // listen: false 表示这次只读取模型来执行操作。计数文本由上方 Consumer 监听。
          Provider.of<CounterModel>(
            context,
            listen: false,
          ).increment();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'ProviderDemo1',
);
