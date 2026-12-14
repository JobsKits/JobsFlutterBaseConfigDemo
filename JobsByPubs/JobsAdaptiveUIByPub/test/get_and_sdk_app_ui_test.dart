// The four app entry points use Flutter's SDK types.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' as cupertino;
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';

// 作用：验证 GetX 与 Flutter SDK 的四种 App 壳在不同平台正确切换。

void main() {
  testWidgets(
    'SDK apps use the target shell with one navigator',
    (
      tester,
    ) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final navigatorKey = GlobalKey<NavigatorState>();
      final messengerKey = GlobalKey<material.ScaffoldMessengerState>();
      final routeObserver = NavigatorObserver();
      const home = Center(
        child: Text('Home'),
      );
      final routes = {
        '/details': (BuildContext _) => const Center(
          child: Text('Details'),
        ),
      };
      final materialSource = material.MaterialApp(
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: messengerKey,
        navigatorObservers: [routeObserver],
        home: home,
        routes: routes,
      );
      final cupertinoSource = cupertino.CupertinoApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [routeObserver],
        home: home,
        routes: routes,
      );

      for (final source in [materialSource.ui, cupertinoSource.ui]) {
        // pumpWidget 将应用放入测试组件树，pumpAndSettle 等待布局和动画安定。
        await tester.pumpWidget(source);
        await tester.pumpAndSettle();
        expect(
          find.byType(Navigator),
          findsOneWidget,
        );
        expect(
          find.byWidget(home),
          findsOneWidget,
        );
        expect(
          find.byType(ios ? cupertino.CupertinoApp : material.MaterialApp),
          findsOneWidget,
        );
        expect(
          find.byType(ios ? material.MaterialApp : cupertino.CupertinoApp),
          findsNothing,
        );
        if (source != cupertinoSource && ios) {
          expect(
            messengerKey.currentState,
            isNotNull,
          );
        }
        final navigator = navigatorKey.currentState!;
        expect(
          routeObserver.navigator,
          same(navigator),
        );
        // pushNamed 发起页面跳转，返回的 Future 要到页面弹出时才完成。
        // 先推进测试帧显示详情，再检查新路由类型并主动 pop。
        navigator.pushNamed<void>('/details');
        await tester.pumpAndSettle();
        final route = ModalRoute.of(tester.element(find.text('Details')));
        expect(
          route,
          ios
              ? isA<cupertino.CupertinoPageRoute<void>>()
              : isA<material.MaterialPageRoute<void>>(),
        );
        navigator.pop();
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
    variant: _mobilePlatforms,
  );

  testWidgets(
    'SDK router configuration survives conversion',
    (tester) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final delegate = _DemoRouterDelegate();
      addTearDown(delegate.dispose);
      final config = RouterConfig<String>(
        routerDelegate: delegate,
      );
      await tester.pumpWidget(
        ios
            ? material.MaterialApp.router(
                routerConfig: config,
              ).ui
            : cupertino.CupertinoApp.router(
                routerConfig: config,
              ).ui,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Router content'),
        findsOneWidget,
      );
      final targetConfig = ios
          ? tester
                .widget<cupertino.CupertinoApp>(
                  find.byType(cupertino.CupertinoApp),
                )
                .routerConfig
          : tester
                .widget<material.MaterialApp>(find.byType(material.MaterialApp))
                .routerConfig;
      expect(
        targetConfig,
        same(config),
      );
    },
    variant: _mobilePlatforms,
  );

  testWidgets(
    'GetX retains lifecycle, bindings, named routes and themes',
    (
      tester,
    ) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final navigatorKey = GlobalKey<NavigatorState>();
      final observer = NavigatorObserver();
      final launches = <String>[];
      final binding = BindingsBuilder(() {
        Get.put(_Counter());
        launches.add('bind');
      });
      final routes = [
        GetPage<void>(
          name: '/details',
          page: () => Obx(() => Text('Count ${Get.find<_Counter>().value}')),
        ),
      ];
      final home = Center(
        child: material.TextButton(
          onPressed: () => Get.toNamed<void>('/details'),
          child: const Text('Open details'),
        ),
      );
      final materialSource = GetMaterialApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [observer],
        initialBinding: binding,
        onInit: () => launches.add('init'),
        onReady: () => launches.add('ready'),
        onDispose: () => launches.add('dispose'),
        getPages: routes,
        home: home,
      );
      final cupertinoSource = GetCupertinoApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [observer],
        initialBinding: binding,
        onInit: () => launches.add('init'),
        onReady: () => launches.add('ready'),
        onDispose: () => launches.add('dispose'),
        getPages: routes,
        home: home,
      );
      expect(
        ios ? cupertinoSource.ui : materialSource.ui,
        same(ios ? cupertinoSource : materialSource),
      );
      addTearDown(Get.reset);

      await tester.pumpWidget(ios ? materialSource.ui : cupertinoSource.ui);
      await tester.pumpAndSettle();
      expect(
        launches,
        ['bind', 'init', 'ready'],
      );
      expect(
        find.byType(ios ? cupertino.CupertinoApp : material.MaterialApp),
        findsOneWidget,
      );
      expect(
        find.byType(Navigator),
        findsOneWidget,
      );
      final navigator = navigatorKey.currentState!;
      expect(
        Get.key,
        same(navigatorKey),
      );
      expect(
        observer.navigator,
        same(navigator),
      );
      expect(
        Get.rootController.scaffoldMessengerKey.currentState,
        isNotNull,
      );
      await tester.tap(find.text('Open details'));
      await tester.pumpAndSettle();
      expect(Get.currentRoute, '/details');
      expect(
        find.text('Count 0'),
        findsOneWidget,
      );
      Get.find<_Counter>().value.value++;
      await tester.pumpAndSettle();
      expect(
        find.text('Count 1'),
        findsOneWidget,
      );

      Get.changeTheme(material.ThemeData.dark());
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Count 1'));
      expect(
        material.Theme.of(context).brightness,
        Brightness.dark,
      );
      if (ios) {
        expect(
          cupertino.CupertinoTheme.of(context).brightness,
          Brightness.dark,
        );
      }
      expect(
        navigatorKey.currentState,
        same(navigator),
      );

      Get.back<void>();
      await tester.pumpAndSettle();
      expect(
        find.text('Open details'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(
        launches,
        ['bind', 'init', 'ready', 'dispose'],
      );
    },
    variant: _mobilePlatforms,
  );

  testWidgets(
    'GetX router uses the original parser and delegate',
    (
      tester,
    ) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final delegate = _DemoRouterDelegate();
      final parser = _DemoRouteParser();
      var initialized = false;
      void init() => initialized = true;
      addTearDown(delegate.dispose);
      addTearDown(Get.reset);

      await tester.pumpWidget(
        ios
            ? GetMaterialApp.router(
                routerDelegate: delegate,
                routeInformationParser: parser,
                onInit: init,
              ).ui
            : GetCupertinoApp.router(
                routerDelegate: delegate,
                routeInformationParser: parser,
                onInit: init,
              ).ui,
      );
      await tester.pumpAndSettle();

      final router = tester.widget<Router<Object>>(find.byType(Router<Object>));
      expect(
        router.routerDelegate,
        same(delegate),
      );
      expect(
        router.routeInformationParser,
        same(parser),
      );
      expect(
        find.text('Router content'),
        findsOneWidget,
      );
      expect(initialized, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _mobilePlatforms,
  );

  testWidgets(
    'nonmobile native platform keeps original app instances',
    (
      _,
    ) async {
      const materialApp = material.MaterialApp(
        home: SizedBox(),
      );
      const cupertinoApp = cupertino.CupertinoApp(
        home: SizedBox(),
      );
      const getMaterial = GetMaterialApp(
        home: SizedBox(),
      );
      const getCupertino = GetCupertinoApp(
        home: SizedBox(),
      );
      expect(
        materialApp.ui,
        same(materialApp),
      );
      expect(
        cupertinoApp.ui,
        same(cupertinoApp),
      );
      expect(
        getMaterial.ui,
        same(getMaterial),
      );
      expect(
        getCupertino.ui,
        same(getCupertino),
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}

// 让同一个 Widget 测试分别使用 iOS 和 Android 的目标平台值。
const _mobilePlatforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

class _Counter extends GetxController {
  final value = 0.obs;
}

class _DemoRouterDelegate extends RouterDelegate<String> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => const Center(
    child: Text('Router content'),
  );

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(String configuration) async {}
}

class _DemoRouteParser extends RouteInformationParser<String> {
  @override
  SynchronousFuture<String> parseRouteInformation(RouteInformation route) =>
      SynchronousFuture(route.uri.path);
}
