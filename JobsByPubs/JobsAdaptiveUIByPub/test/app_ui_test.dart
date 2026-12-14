import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
// Exercise old SDK descendants alongside the split Material package.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk_material;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/app_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证 UI 包 App 壳切换后主题、路由和页面显示的行为。

void main() {
  testWidgets(
    'both source styles use the system shell and same page',
    (
      tester,
    ) async {
      const materialSource = material.MaterialApp(
        home: _sharedPage,
        title: '标题',
      );
      const cupertinoSource = cupertino.CupertinoApp(
        home: _sharedPage,
        title: '标题',
      );
      final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
      expect(
        isIOS ? cupertinoSource.ui : materialSource.ui,
        same(isIOS ? cupertinoSource : materialSource),
      );

      for (final app in [materialSource.ui, cupertinoSource.ui]) {
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        expect(
          find.byType(Navigator),
          findsOneWidget,
        );
        expect(
          find.byWidget(_sharedPage),
          findsOneWidget,
        );
        if (isIOS) {
          final target = tester.widget<cupertino.CupertinoApp>(
            find.byType(cupertino.CupertinoApp),
          );
          expect(
            target.home,
            same(_sharedPage),
          );
          expect(target.title, '标题');
          expect(
            find.byType(material.MaterialApp),
            findsNothing,
          );
        } else {
          final target = tester.widget<material.MaterialApp>(
            find.byType(material.MaterialApp),
          );
          expect(
            target.home,
            same(_sharedPage),
          );
          expect(target.title, '标题');
          expect(
            find.byType(cupertino.CupertinoApp),
            findsNothing,
          );
        }
      }
    },
    variant: _mobilePlatforms,
  );

  testWidgets(
    'Material shell conversion retains routing and dependencies',
    (
      tester,
    ) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      final messengerKey = GlobalKey<material.ScaffoldMessengerState>();
      final routeObserver = NavigatorObserver();
      var builderCalls = 0;
      final app = material.MaterialApp(
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: messengerKey,
        navigatorObservers: [routeObserver],
        locale: const Locale('zh'),
        supportedLocales: _locales,
        theme: material.ThemeData.light(),
        darkTheme: material.ThemeData.dark(),
        themeMode: material.ThemeMode.system,
        home: const sdk_material.Scaffold(
          body: _sharedPage,
        ),
        onGenerateRoute: (settings) => cupertino.CupertinoPageRoute<void>(
          settings: settings,
          builder: (_) => const Center(
            child: Text('命名路由'),
          ),
        ),
        builder: (context, child) {
          builderCalls++;
          expect(
            Localizations.localeOf(context),
            const Locale('zh'),
          );
          expect(
            material.MaterialLocalizations.of(context),
            isNotNull,
          );
          expect(
            sdk_material.MaterialLocalizations.of(context),
            isNotNull,
          );
          expect(
            cupertino.CupertinoLocalizations.of(context),
            isNotNull,
          );
          return child!;
        },
      );
      await tester.pumpWidget(app.ui);
      await tester.pumpAndSettle();
      final target = tester.widget<cupertino.CupertinoApp>(
        find.byType(cupertino.CupertinoApp),
      );
      expect(
        target.navigatorKey,
        same(navigatorKey),
      );
      expect(
        target.navigatorObservers!.single,
        same(routeObserver),
      );
      expect(
        target.onGenerateRoute,
        same(app.onGenerateRoute),
      );
      expect(
        messengerKey.currentState,
        isNotNull,
      );
      final navigator = navigatorKey.currentState!;
      navigator.pushNamed<void>('/detail');
      await tester.pumpAndSettle();
      expect(
        find.text('命名路由'),
        findsOneWidget,
      );
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpAndSettle();
      final context = tester.element(find.text('命名路由'));
      expect(
        cupertino.CupertinoTheme.of(context).brightness,
        Brightness.dark,
      );
      expect(
        material.Theme.of(context).brightness,
        Brightness.dark,
      );
      expect(
        navigatorKey.currentState,
        same(navigator),
      );
      expect(
        find.byType(Navigator),
        findsOneWidget,
      );
      expect(
        builderCalls,
        greaterThan(0),
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'Cupertino shell conversion applies explicit brightness and locale',
    (tester) async {
      await tester.pumpWidget(
        const cupertino.CupertinoApp(
          home: _sharedPage,
          theme: cupertino.CupertinoThemeData(
            brightness: Brightness.dark,
          ),
          locale: Locale('zh'),
          supportedLocales: _locales,
        ).ui,
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byWidget(_sharedPage));
      expect(
        material.Theme.of(context).brightness,
        Brightness.dark,
      );
      expect(
        Localizations.localeOf(context),
        const Locale('zh'),
      );
      expect(
        find.byType(Navigator),
        findsOneWidget,
      );
    },
    variant: _android,
  );

  testWidgets(
    'converted shell passes the RouterConfig through',
    (
      tester,
    ) async {
      final delegate = _DemoRouterDelegate();
      addTearDown(delegate.dispose);
      final config = RouterConfig<String>(
        routerDelegate: delegate,
      );
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await tester.pumpWidget(
          material.MaterialApp.router(
            routerConfig: config,
          ).ui,
        );
        final target = tester.widget<cupertino.CupertinoApp>(
          find.byType(cupertino.CupertinoApp),
        );
        expect(
          target.routerConfig,
          same(config),
        );
      } else {
        await tester.pumpWidget(
          cupertino.CupertinoApp.router(
            routerConfig: config,
          ).ui,
        );
        final target = tester.widget<material.MaterialApp>(
          find.byType(material.MaterialApp),
        );
        expect(
          target.routerConfig,
          same(config),
        );
      }
      expect(
        find.byWidget(_sharedPage),
        findsOneWidget,
      );
    },
    variant: _mobilePlatforms,
  );

  testWidgets(
    'routes and pages retain typed metadata across both platforms',
    (
      tester,
    ) async {
      const settings = RouteSettings(
        name: '/detail',
        arguments: 3,
      );
      final materialRoute = material.MaterialPageRoute<int>(
        settings: settings,
        builder: (context) => _sharedPage,
        fullscreenDialog: true,
        maintainState: false,
        barrierDismissible: true,
      );
      final cupertinoRoute = cupertino.CupertinoPageRoute<int>(
        settings: settings,
        builder: (context) => _sharedPage,
        fullscreenDialog: true,
        maintainState: false,
        barrierDismissible: true,
      );
      const materialPage = material.MaterialPage<int>(
        child: _sharedPage,
        name: '/detail',
        arguments: 3,
        canPop: false,
        key: ValueKey('detail'),
        restorationId: 'detail',
      );
      const cupertinoPage = cupertino.CupertinoPage<int>(
        child: _sharedPage,
        name: '/detail',
        arguments: 3,
        canPop: false,
        key: ValueKey('detail'),
        restorationId: 'detail',
      );
      final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
      expect(
        isIOS ? cupertinoRoute.ui : materialRoute.ui,
        same(isIOS ? cupertinoRoute : materialRoute),
      );
      final PageRoute<int> route = isIOS ? materialRoute.ui : cupertinoRoute.ui;
      if (isIOS) {
        expect(
          route,
          isA<cupertino.CupertinoPageRoute<int>>(),
        );
      } else {
        expect(
          route,
          isA<material.MaterialPageRoute<int>>(),
        );
      }
      expect(
        route.settings,
        same(settings),
      );
      expect(route.fullscreenDialog, isTrue);
      expect(route.maintainState, isFalse);
      expect(route.barrierDismissible, isTrue);

      final Page<int> page = isIOS ? materialPage.ui : cupertinoPage.ui;
      if (isIOS) {
        expect(
          page,
          isA<cupertino.CupertinoPage<int>>(),
        );
      } else {
        expect(
          page,
          isA<material.MaterialPage<int>>(),
        );
      }
      expect(page.name, '/detail');
      expect(page.arguments, 3);
      expect(page.canPop, isFalse);
      expect(
        page.key,
        const ValueKey('detail'),
      );
      expect(page.restorationId, 'detail');
    },
    variant: _mobilePlatforms,
  );
}

const _sharedPage = Center(
  child: Text('业务页面'),
);
const _locales = [Locale('en', 'US'), Locale('zh')];
const _mobilePlatforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});
const _iOS = TargetPlatformVariant({TargetPlatform.iOS});
const _android = TargetPlatformVariant({TargetPlatform.android});

class _DemoRouterDelegate extends RouterDelegate<String> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => _sharedPage;

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(String configuration) async {}
}
