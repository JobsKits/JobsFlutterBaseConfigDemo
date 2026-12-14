import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例一/MyTabCtrl.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@全局路由观察/Pages.dart';

// 作用：切换第一种标签分页示例，观察标签控制器与内容页的同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例一/HomePage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '标签分页示例一',
);

const demoDescription = '切换第一种标签分页示例，观察标签控制器与内容页的同步。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner.builder(
    title: '简单测试'.tr,
    builder: (ctx) => HomePage(),
  ),
);

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final MyTabCtrl tabController = Get.put(MyTabCtrl());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        switch (tabController.currentIndex.value) {
          case 0:
            return tabController.pageA ??= const LazyLoadWidget('PageA');
          case 1:
            return tabController.pageB ??= const LazyLoadWidget('PageB');
          case 2:
            return tabController.pageC ??= const LazyLoadWidget('PageC');
          default:
            return tabController.pageA ??= const LazyLoadWidget('PageA');
        }
      }),
      // Obx 追踪构建时读到的 Rx 值。修改这些值只会重建这个观察区域。
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: tabController.currentIndex.value,
          onTap: tabController.changeTabIndex,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'A'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.business),
              label: 'B'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: 'C'.tr,
            ),
          ],
        ),
      ),
    );
  }
}

class LazyLoadWidget extends StatelessWidget {
  final String page;
  const LazyLoadWidget(
    this.page, {
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    // FutureBuilder 按异步快照重建界面。future 提供任务，builder 根据等待、失败和完成状态绘制。
    return FutureBuilder(
      future: Future.delayed(
        const Duration(
          milliseconds: 500,
        ),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (page == 'PageA') {
            return const PageA();
          } else if (page == 'PageB') {
            return const PageB();
          } else if (page == 'PageC') {
            return const PageC();
          } else {
            return Center(
              child: LegacyText('Unknown page'.tr),
            );
          }
        } else {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
      },
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'HomePage·101',
);
