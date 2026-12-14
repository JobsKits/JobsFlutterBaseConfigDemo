import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例二/JobsGetXTool.dart'
    show JobsFind;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例一/MyTabCtrl.dart';

// 作用：切换第二种标签示例的标签，查看选中项与内页如何联动。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例二/HomePage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '标签分页示例二',
);

const demoDescription = '切换第二种标签示例的标签，查看选中项与内页如何联动。';

void legacyOriginalMain() {
  legacyCaptureApp(
    JobsGetRunner.builder(
      title: '简单测试'.tr,
      bindings: BindingsBuilder(() {
        Get.put(
          MyTabCtrl(),
          permanent: true,
        ); // ✅ 注册为全局唯一控制器
      }),
      builder: (ctx) => Center(
        child: HomePage(),
      ),
    ),
  );
}

class HomePage extends StatelessWidget {
  HomePage({super.key});

  late final MyTabCtrl tabController = JobsFind(MyTabCtrl());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return IndexedStack(
          index: tabController.currentIndex.value,
          children: [
            tabController.pageA ?? Container(),
            tabController.pageB ?? Container(),
            tabController.pageC ?? Container(),
          ],
        );
      }),
      // Obx 追踪构建时读到的 Rx 值。修改这些值只会重建这个观察区域。
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: tabController.currentIndex.value,
          onTap: tabController.changeTabIndex,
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
  title: 'HomePage',
);
