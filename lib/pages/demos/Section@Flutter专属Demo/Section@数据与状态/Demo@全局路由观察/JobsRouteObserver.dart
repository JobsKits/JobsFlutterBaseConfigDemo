import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例一/MyTabCtrl.dart';
import 'package:jobs_flutter_base_config/commons/core/app_config.dart';
import 'Pages.dart';

// 作用：切换路由并查看全局 RouteObserver 对页面进出事件的观察结果。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@全局路由观察/JobsRouteObserver.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '全局路由观察',
);

const demoDescription = '切换路由并查看全局 RouteObserver 对页面进出事件的观察结果。';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    PageA(
      onTap: () {
        if (Get.isRegistered<MyTabCtrl>()) {
          Get.find<MyTabCtrl>().changeTabIndex(1); // 跳转到 PageB tab
        }
        Get.to(() => const PageB()); // 👈 免路由表跳转
      },
      buttonChild: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_forward),
          SizedBox(
            width: 8.dw,
          ),
          LegacyText('跳转到 B 页面'.tr),
        ],
      ),
    ),
    navigatorObservers: [routeObserver],
    title: '路由变化的监听测试'.tr,
  ),
);

/// 自定义路由监听器
class JobsRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    debugLog('🟢 Push -> ${route.settings.name}');
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    debugLog('🔴 Pop <- ${route.settings.name}');
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    super.didRemove(route, previousRoute);
    debugLog('🗑 Remove -> ${route.settings.name}');
  }

  @override
  void didReplace({
    Route? newRoute,
    Route? oldRoute,
  }) {
    super.didReplace(
      newRoute: newRoute,
      oldRoute: oldRoute,
    );
    debugLog('🔁 Replace -> ${newRoute?.settings.name}');
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'JobsRouteObserver',
);
