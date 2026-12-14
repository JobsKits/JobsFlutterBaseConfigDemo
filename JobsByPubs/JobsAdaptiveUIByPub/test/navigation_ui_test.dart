import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:jobs_adaptive_ui/src/navigation_ui.dart';

// 作用：验证顶部栏、底部标签、抽屉和平台导航容器。

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const android = TargetPlatformVariant({TargetPlatform.android});

  testWidgets(
    'Material rail sidebar keeps selection rules on iOS',
    (
      tester,
    ) async {
      var selectedDestination = -1;
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: Row(
              children: [
                material.NavigationRail(
                  extended: true,
                  selectedIndex: 0,
                  onDestinationSelected: (index) => selectedDestination = index,
                  destinations: const [
                    material.NavigationRailDestination(
                      icon: Icon(cupertino.CupertinoIcons.home),
                      label: Text('Home'),
                    ),
                    material.NavigationRailDestination(
                      icon: Icon(cupertino.CupertinoIcons.person),
                      label: Text('Profile'),
                    ),
                    material.NavigationRailDestination(
                      disabled: true,
                      icon: Icon(cupertino.CupertinoIcons.lock),
                      label: Text('Disabled'),
                    ),
                  ],
                ).ui,
                const Expanded(
                  child: Center(
                    child: Text('Shared body'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(material.NavigationRail),
        findsNothing,
      );
      expect(
        find.byType(cupertino.CupertinoButton),
        findsNWidgets(3),
      );
      expect(
        find.text('Shared body'),
        findsOneWidget,
      );
      await tester.tap(find.text('Profile'));
      expect(selectedDestination, 1);
      await tester.tap(find.text('Disabled'));
      expect(selectedDestination, 1);
    },
    variant: ios,
  );

  testWidgets(
    'Material TabBar preserves the controller and callback on iOS',
    (
      tester,
    ) async {
      var observed = -1;
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: material.DefaultTabController(
            length: 2,
            child: Builder(
              builder: (context) {
                return cupertino.CupertinoPageScaffold(
                  navigationBar: cupertino.CupertinoNavigationBar(
                    bottom: material.TabBar(
                      tabs: const [Text('Home'), Text('Profile')],
                      onTap: (index) => observed = index,
                    ).ui,
                  ),
                  child: AnimatedBuilder(
                    animation: material.DefaultTabController.of(context),
                    builder: (context, _) => Text(
                      'Tab ${material.DefaultTabController.of(context).index}',
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(material.TabBar),
        findsNothing,
      );
      expect(
        find.byType(cupertino.CupertinoSlidingSegmentedControl<int>),
        findsOneWidget,
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tab 1'),
        findsOneWidget,
      );
      expect(observed, 1);
    },
    variant: ios,
  );

  testWidgets(
    'Cupertino tab view retains its own Navigator on Android',
    (
      tester,
    ) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      final observer = _PushObserver();
      await tester.pumpWidget(
        material.MaterialApp(
          home: cupertino.CupertinoTabView(
            navigatorKey: navigatorKey,
            navigatorObservers: [observer],
            builder: (context) => const Center(
              child: Text('Tab home'),
            ),
            routes: {
              '/details': (context) => const Center(
                child: Text('Tab details'),
              ),
            },
          ).ui,
        ),
      );
      await tester.pumpAndSettle();
      final navigator = navigatorKey.currentState!;
      expect(
        observer.lastPushed,
        isA<material.MaterialPageRoute<dynamic>>(),
      );
      expect(
        find.text('Tab home'),
        findsOneWidget,
      );

      navigator.pushNamed('/details');
      await tester.pumpAndSettle();
      expect(
        observer.lastPushed?.settings.name,
        '/details',
      );
      expect(
        find.text('Tab details'),
        findsOneWidget,
      );
      navigator.pop();
      await tester.pumpAndSettle();
      expect(
        find.text('Tab home'),
        findsOneWidget,
      );
    },
    variant: android,
  );

  testWidgets(
    'Material page keeps its slots and shows Cupertino chrome',
    (
      tester,
    ) async {
      final sourceKey = GlobalKey<material.ScaffoldState>();
      final drawerChanges = <bool>[];
      var floatingActionTaps = 0;
      var selectedDestination = -1;
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: material.Scaffold(
            key: sourceKey,
            appBar: material.AppBar(
              title: const Text('Notebook'),
            ).ui,
            body: const Center(
              child: Text('Shared page'),
            ),
            drawer: const material.Drawer(
              child: Center(
                child: Text('Drawer contents'),
              ),
            ),
            onDrawerChanged: drawerChanges.add,
            floatingActionButton: material.FloatingActionButton(
              onPressed: () => floatingActionTaps++,
              child: const Text('Add'),
            ),
            bottomNavigationBar: material.NavigationBar(
              onDestinationSelected: (index) => selectedDestination = index,
              destinations: const [
                material.NavigationDestination(
                  icon: Icon(cupertino.CupertinoIcons.home),
                  label: 'Home',
                ),
                material.NavigationDestination(
                  icon: Icon(cupertino.CupertinoIcons.person),
                  label: 'Profile',
                ),
                material.NavigationDestination(
                  enabled: false,
                  icon: Icon(cupertino.CupertinoIcons.lock),
                  label: 'Disabled',
                ),
              ],
            ),
          ).ui,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(cupertino.CupertinoPageScaffold),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoNavigationBar),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoTabBar),
        findsOneWidget,
      );
      expect(
        find.byType(material.AppBar),
        findsNothing,
      );
      expect(
        find.byType(material.FloatingActionButton),
        findsNothing,
      );
      expect(
        find.text('Shared page'),
        findsOneWidget,
      );
      expect(
        sourceKey.currentState,
        isNotNull,
      );

      await tester.tap(find.text('Profile'));
      expect(selectedDestination, 1);
      await tester.tap(find.text('Disabled'));
      expect(selectedDestination, 1);
      await tester.tap(find.text('Add'));
      expect(floatingActionTaps, 1);
      await tester.tap(find.byIcon(cupertino.CupertinoIcons.line_horizontal_3));
      await tester.pumpAndSettle();
      expect(
        find.text('Drawer contents'),
        findsOneWidget,
      );
      expect(
        drawerChanges,
        [true],
      );
    },
    variant: ios,
  );

  testWidgets(
    'Cupertino page and its navigation bar render Material on Android',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        material.MaterialApp(
          home: cupertino.CupertinoPageScaffold(
            navigationBar: cupertino.CupertinoNavigationBar(
              middle: const Text('Notebook'),
              trailing: GestureDetector(
                onTap: () => taps++,
                child: const Text('Save'),
              ),
            ).ui,
            child: const Center(
              child: Text('Shared page'),
            ),
          ).ui,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(material.Scaffold),
        findsOneWidget,
      );
      expect(
        find.byType(material.AppBar),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoNavigationBar),
        findsNothing,
      );
      expect(
        find.text('Shared page'),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    },
    variant: android,
  );

  testWidgets(
    'Cupertino tab scaffold keeps controller and tab taps on Android',
    (tester) async {
      final controller = cupertino.CupertinoTabController();
      addTearDown(controller.dispose);
      final tabs = <int>[];
      await tester.pumpWidget(
        material.MaterialApp(
          home: cupertino.CupertinoTabScaffold(
            controller: controller,
            tabBuilder: (context, index) => Center(
              child: Text('Tab $index'),
            ),
            tabBar: cupertino.CupertinoTabBar(
              onTap: tabs.add,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(cupertino.CupertinoIcons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(cupertino.CupertinoIcons.person),
                  label: 'Profile',
                ),
              ],
            ).ui,
          ).ui,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(material.NavigationBar),
        findsOneWidget,
      );
      expect(
        find.text('Tab 0'),
        findsOneWidget,
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(controller.index, 1);
      expect(
        tabs,
        [1],
      );
      expect(
        find.text('Tab 1'),
        findsOneWidget,
      );
      controller.index = 0;
      await tester.pumpAndSettle();
      expect(
        find.text('Tab 0'),
        findsOneWidget,
      );
    },
    variant: android,
  );

  testWidgets(
    'Material sliver navigation remains usable as an iOS sliver',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: CustomScrollView(
              slivers: [
                const material.SliverAppBar.large(
                  title: Text('Notebook'),
                ).ui,
                const SliverToBoxAdapter(
                  child: Text('Shared page'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoSliverNavigationBar),
        findsOneWidget,
      );
      expect(
        find.byType(material.SliverAppBar),
        findsNothing,
      );
      expect(
        find.text('Shared page'),
        findsOneWidget,
      );
    },
    variant: ios,
  );

  testWidgets(
    'Cupertino sliver navigation remains usable as an Android sliver',
    (tester) async {
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: CustomScrollView(
              slivers: [
                const cupertino.CupertinoSliverNavigationBar(
                  largeTitle: Text('Notebook'),
                ).ui,
                const SliverToBoxAdapter(
                  child: Text('Shared page'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(material.SliverAppBar),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoSliverNavigationBar),
        findsNothing,
      );
      expect(
        find.text('Shared page'),
        findsOneWidget,
      );
    },
    variant: android,
  );
}

class _PushObserver extends NavigatorObserver {
  Route<dynamic>? lastPushed;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPushed = route;
  }
}
