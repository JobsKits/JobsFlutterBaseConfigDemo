import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/navigation_parts_ui.dart';
import 'package:jobs_adaptive_ui/src/navigation_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证导航项目、分页滑动和折叠标题的平台行为。

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});

  testWidgets(
    'iOS tab labels and tab swipe share the original controller',
    (
      tester,
    ) async {
      final controller = material.TabController(
        length: 2,
        vsync: tester,
      );
      addTearDown(controller.dispose);
      var updates = 0;
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            navigationBar: cupertino.CupertinoNavigationBar(
              bottom: material.TabBar(
                controller: controller,
                tabs: [
                  const material.Tab(
                    text: 'First',
                  ).ui,
                  const material.Tab(
                    text: 'Second',
                  ).ui,
                ],
              ).ui,
            ),
            child: Column(
              children: [
                Expanded(
                  child: NotificationListener<ScrollUpdateNotification>(
                    onNotification: (_) {
                      updates++;
                      return false;
                    },
                    child: material.TabBarView(
                      controller: controller,
                      children: const [
                        Center(
                          child: Text('First page'),
                        ),
                        Center(
                          child: Text('Second page'),
                        ),
                      ],
                    ).ui,
                  ),
                ),
                material.TabPageSelector(
                  controller: controller,
                ).ui,
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(
        find.byType(material.Tab),
        findsNothing,
      );
      final pageView = tester.widget<PageView>(find.byType(PageView));
      expect(
        pageView.physics?.parent,
        isA<BouncingScrollPhysics>(),
      );
      expect(
        find.text('First page'),
        findsOneWidget,
      );
      await tester.fling(
        find.byType(PageView),
        const Offset(-650, 0),
        1600,
      );
      await tester.pumpAndSettle();
      expect(
        updates,
        greaterThan(0),
      );
      expect(controller.index, 1);
      expect(
        find.text('Second page'),
        findsOneWidget,
      );
      final dots = tester
          .widgetList<material.TabPageSelectorIndicator>(
            find.byType(material.TabPageSelectorIndicator),
          )
          .toList();
      expect(
        dots,
        hasLength(2),
      );
      expect(
        dots.last.borderStyle,
        BorderStyle.none,
      );
      expect(
        dots.first.backgroundColor,
        isNot(dots.last.backgroundColor),
      );
    },
    variant: ios,
  );

  testWidgets(
    'typed navigation destinations preserve selection and disabled state',
    (tester) async {
      final selections = <int>[];
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            bottomNavigationBar: material.NavigationBar(
              onDestinationSelected: selections.add,
              destinations: [
                const material.NavigationDestination(
                  icon: Icon(cupertino.CupertinoIcons.house),
                  label: 'Home',
                ).ui,
                const material.NavigationDestination(
                  icon: Icon(cupertino.CupertinoIcons.person),
                  label: 'Person',
                ).ui,
                const material.NavigationDestination(
                  enabled: false,
                  icon: Icon(cupertino.CupertinoIcons.lock),
                  label: 'Locked',
                ).ui,
              ],
            ).ui,
            body: material.NavigationDrawer(
              onDestinationSelected: selections.add,
              children: [
                const material.NavigationDrawerDestination(
                  icon: Icon(cupertino.CupertinoIcons.camera),
                  label: Text('Camera'),
                ).ui,
                const material.NavigationDrawerDestination(
                  icon: Icon(cupertino.CupertinoIcons.bell),
                  label: Text('Alerts'),
                ).ui,
                const material.NavigationDrawerDestination(
                  enabled: false,
                  icon: Icon(cupertino.CupertinoIcons.lock),
                  label: Text('Restricted'),
                ).ui,
              ],
            ).ui,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoTabBar),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoListTile),
        findsNWidgets(3),
      );
      await tester.tap(find.text('Person'));
      await tester.tap(find.text('Alerts'));
      await tester.tap(find.text('Locked'));
      await tester.tap(find.text('Restricted'));
      expect(
        selections,
        [1, 1],
      );
    },
    variant: ios,
  );

  testWidgets(
    'destination styling also works in an unadapted owning bar',
    (
      tester,
    ) async {
      var touched = -1;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            bottomNavigationBar: material.NavigationBar(
              onDestinationSelected: (index) => touched = index,
              destinations: [
                const material.NavigationDestination(
                  icon: Icon(cupertino.CupertinoIcons.house),
                  label: 'Home',
                ).ui,
                const material.NavigationDestination(
                  icon: Icon(cupertino.CupertinoIcons.person),
                  label: 'Person',
                ).ui,
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final person = tester.widget<Text>(find.text('Person'));
      expect(
        person.style?.fontSize,
        isNotNull,
      );
      expect(
        person.style?.fontSize,
        lessThanOrEqualTo(12),
      );
      await tester.tap(find.text('Person'));
      expect(touched, 1);
    },
    variant: ios,
  );

  testWidgets(
    'navigation indicator retains animation and selected dimensions',
    (tester) async {
      final animation = AnimationController(
        vsync: tester,
      );
      addTearDown(animation.dispose);
      final key = UniqueKey();
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Center(
            child: material.NavigationIndicator(
              key: key,
              animation: animation,
              width: 37,
              height: 19,
            ).ui,
          ),
        ),
      );
      final indicator = tester.widget<FadeTransition>(find.byKey(key));
      expect(
        indicator.opacity,
        same(animation),
      );
      expect(
        tester.getSize(find.byKey(key)),
        const Size(37, 19),
      );
      animation.value = 0.75;
      await tester.pump();
      expect(
        indicator.opacity.value,
        0.75,
      );
      expect(
        find.byType(material.NavigationIndicator),
        findsNothing,
      );
    },
    variant: ios,
  );

  testWidgets(
    'iOS flexible space retains sliver parallax and large title',
    (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      const artwork = ValueKey('artwork');
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: CustomScrollView(
              controller: controller,
              slivers: [
                material.SliverAppBar(
                  expandedHeight: 204,
                  pinned: true,
                  flexibleSpace: const material.FlexibleSpaceBar(
                    title: Text('Large title'),
                    background: ColoredBox(
                      key: artwork,
                      color: Color(0xff224488),
                    ),
                  ).ui,
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(
                    height: 1200,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final titleContext = tester.element(find.text('Large title'));
      expect(
        DefaultTextStyle.of(titleContext).style.color?.toARGB32(),
        cupertino.CupertinoColors.label.resolveFrom(titleContext).toARGB32(),
      );
      final before = tester.getTopLeft(find.byKey(artwork));
      controller.jumpTo(64);
      await tester.pump();
      final after = tester.getTopLeft(find.byKey(artwork));
      expect(
        after.dy,
        lessThan(before.dy),
      );
      expect(
        after.dy,
        greaterThan(before.dy - 64),
      );
      expect(
        find.text('Large title'),
        findsOneWidget,
      );
    },
    variant: ios,
  );
}
