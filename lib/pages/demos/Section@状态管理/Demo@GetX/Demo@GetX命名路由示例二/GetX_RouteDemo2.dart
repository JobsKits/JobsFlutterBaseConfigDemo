import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：通过 GetX 命名路由进入示例页面，查看对应路由配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX命名路由示例二/GetX_RouteDemo2.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'GetX命名路由示例二',
);

const demoDescription = '通过 GetX 命名路由进入示例页面，查看对应路由配置。';

// 定义了如何注入HomeController
// 利用GetX做路由管理
void legacyOriginalMain() {
  legacyCaptureApp(
    LegacyAppBoundary(
      app: GetMaterialApp(
        title: 'Navigation Demo',
        initialRoute: '/',
        getPages: [
          // 用 name 给路由命名，用 page 配置页面构建函数。若接入 binding，进入路由时会注册依赖。
          GetPage(
            name: '/',
            page: () => const HomeScreen(),
          ),
          GetPage(
            name: '/details',
            page: () => const DetailsScreen(),
          ),
        ],
      ),
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Home'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            legacyToNamed('/details');
          },
          child: const LegacyText('Go to Details'),
        ),
      ),
    );
  }
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Details'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            legacyBack(); // 返回上一个页面
          },
          child: const LegacyText('Go back'),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'GetX_RouteDemo2',
);
