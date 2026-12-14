import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例一/MyTabCtrl.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例四/HomeBinding.dart';

// 作用：切换第四种标签分页的标签，观察页索引同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例四/HomePage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '标签分页示例四',
);

const demoDescription = '切换第四种标签分页的标签，观察页索引同步。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    HomePage(),
    bindings: HomeBinding(),
    title: '简单测试'.tr,
  ),
);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    late final MyTabCtrl homeController;
    if (Get.isRegistered<MyTabCtrl>()) {
      homeController = Get.find<MyTabCtrl>();
    }
    return Scaffold(
      body: Obx(() {
        return IndexedStack(
          index: homeController.currentIndex.value,
          children: [
            homeController.pageA ?? Container(),
            homeController.pageB ?? Container(),
            homeController.pageC ?? Container(),
          ],
        );
      }),
      // Obx 追踪构建时读到的 Rx 值。修改这些值只会重建这个观察区域。
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: homeController.currentIndex.value,
          onTap: (index) {
            homeController.changeTabIndex(index);
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: legacyControlLabel(context, 'A'),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.business),
              label: legacyControlLabel(context, 'B'),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: legacyControlLabel(context, 'C'),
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
  title: 'HomePage·108',
);
