import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@回调函数与语言参数/ACtrl.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：传递函数和语言参数，查看回调执行及参数如何影响展示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@回调函数与语言参数/BlockDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '回调函数与语言参数',
);

const demoDescription = '传递函数和语言参数，查看回调执行及参数如何影响展示。';

// 模拟 Objective-C 中的 Block
void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: GetMaterialApp(
        home: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
  final ACtrl aCtrl = Get.put(ACtrl());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Locale Callback Example'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () {
                // 在外层设置回调函数
                aCtrl.setLocaleCallback(() {
                  return Get.deviceLocale ?? const Locale('en', 'US');
                });
                legacyDebugPrint("Callback has been set.");
              },
              child: const LegacyText('Set Locale Callback'),
            ),
            ElevatedButton(
              onPressed: () {
                aCtrl.useLocaleCallback();
                aCtrl.useJobsCallback();
              },
              child: const LegacyText('Use Locale Callback'),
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
  title: 'BlockDemo',
);
