import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：点击调用入口，观察 GlobalKey 如何访问已有子控件实例的方法。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@通过全局键调用实例/InvokeInstanceFuncDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '通过全局键调用实例',
);

const demoDescription = '点击调用入口，观察 GlobalKey 如何访问已有子控件实例的方法。';

void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        title: 'Flutter Demo',
        home: HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  // 定义GlobalKey
  final GlobalKey<_AState> _aKey = GlobalKey<_AState>();

  HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    //其他地方用这个aKey
    // Get.put(_aKey);
    // final GlobalKey<_AState> _aKey = Get.find();
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Home Page'),
      ),
      body: Column(
        children: [
          A(
            key: _aKey,
          ),
          ElevatedButton(
            onPressed: () {
              // 通过GlobalKey调用实例方法
              _aKey.currentState?.dd();
            },
            child: const LegacyText('Call Instance Method'),
          ),
        ],
      ),
    );
  }
}

class A extends StatefulWidget {
  const A({super.key});

  @override
  State<A> createState() => _AState();
}

class _AState extends State<A> {
  void dd() {
    legacyDebugPrint("sss");
  }

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: LegacyText('Main Page Content'),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => HomePage();
