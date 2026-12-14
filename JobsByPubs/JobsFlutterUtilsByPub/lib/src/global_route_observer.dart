import 'package:flutter/widgets.dart';

// 作用：记录应用导航栈变化并向订阅页面转发路由事件。

/// 在调试控制台观察使用方的已命名路由。
class GlobalRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _log('push', route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _log('pop', route, previousRoute);
  }

  @override
  void didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    super.didReplace(
      newRoute: newRoute,
      oldRoute: oldRoute,
    );
    _log('replace', newRoute, oldRoute);
  }

  void _log(
    String action,
    Route<dynamic>? route,
    Route<dynamic>? previous,
  ) {
    final name = route?.settings.name;
    if (name == null || name.isEmpty) return;
    debugPrint(
      'Jobs Flutter $action $name (${previous?.settings.name ?? '—'})',
    );
  }
}
