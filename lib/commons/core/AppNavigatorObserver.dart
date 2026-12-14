import 'package:flutter/widgets.dart';
import 'package:flutter_plugin_engagelab/flutter_plugin_engagelab.dart';

// 作用：记录路由进入、退出与替换，供全局导航观察使用。

/// 用于：路由变化的监听
class AppNavigatorObserver extends RouteObserver<PageRoute<dynamic>> {
  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    // 监听返回事件
    if (route.settings.name != null && route.settings.name!.isNotEmpty) {
      FlutterPluginEngagelab.printMy("页面返回了: ${route.settings.name}");
    }
  }
}
