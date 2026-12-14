import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/refresh_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证适配后的刷新手势和异步回调。

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const android = TargetPlatformVariant({TargetPlatform.android});

  testWidgets(
    'Material refresh on iOS keeps its key and Cupertino spinner',
    (
      tester,
    ) async {
      final key = GlobalKey<material.RefreshIndicatorState>();
      final result = Completer<void>();
      var requests = 0;
      TargetPlatform? bodyPlatform;

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: material.Theme(
              data: material.ThemeData(
                platform: TargetPlatform.android,
              ),
              child: material.RefreshIndicator(
                key: key,
                triggerMode: material.RefreshIndicatorTriggerMode.anywhere,
                displacement: 58,
                onRefresh: () {
                  requests++;
                  return result.future;
                },
                child: Builder(
                  builder: (context) {
                    bodyPlatform = material.Theme.of(context).platform;
                    return ListView(
                      children: const [Text('List')],
                    );
                  },
                ),
              ).ui,
            ),
          ),
        ),
      );

      expect(
        bodyPlatform,
        TargetPlatform.android,
      );
      final state = key.currentState!;
      final source = tester.widget<material.RefreshIndicator>(find.byKey(key));
      expect(
        source.triggerMode,
        material.RefreshIndicatorTriggerMode.anywhere,
      );
      expect(source.displacement, 58);
      final request = state.show();
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 250,
        ),
      );

      expect(requests, 1);
      expect(
        key.currentState,
        same(state),
      );
      expect(
        find.byType(cupertino.CupertinoActivityIndicator),
        findsOneWidget,
      );
      expect(
        find.byType(material.RefreshProgressIndicator),
        findsNothing,
      );

      result.complete();
      await tester.pumpAndSettle();
      await request;
    },
    variant: ios,
  );

  testWidgets(
    'Material no-spinner refresh keeps its status listener',
    (
      tester,
    ) async {
      final key = GlobalKey<material.RefreshIndicatorState>();
      final result = Completer<void>();
      final statuses = <material.RefreshIndicatorStatus?>[];
      final original = material.RefreshIndicator.noSpinner(
        key: key,
        onStatusChange: statuses.add,
        onRefresh: () => result.future,
        child: ListView(
          children: const [Text('List')],
        ),
      );
      expect(
        original.ui,
        same(original),
      );

      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: original.ui,
          ),
        ),
      );
      final request = key.currentState!.show();
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 250,
        ),
      );
      expect(
        statuses,
        contains(material.RefreshIndicatorStatus.snap),
      );
      expect(
        find.byType(cupertino.CupertinoActivityIndicator),
        findsNothing,
      );
      expect(
        find.byType(material.RefreshProgressIndicator),
        findsNothing,
      );

      result.complete();
      await tester.pumpAndSettle();
      await request;
    },
    variant: ios,
  );

  testWidgets(
    'Cupertino sliver keeps Android pull trigger and callback layout',
    (tester) async {
      final key = GlobalKey();
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final result = Completer<void>();
      var requests = 0;

      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: CustomScrollView(
              controller: scrollController,
              slivers: [
                cupertino.CupertinoSliverRefreshControl(
                  key: key,
                  refreshTriggerPullDistance: 80,
                  refreshIndicatorExtent: 54,
                  onRefresh: () {
                    requests++;
                    return result.future;
                  },
                ),
                const SliverToBoxAdapter(
                  child: Text('List'),
                ),
              ],
            ).ui,
          ),
        ),
      );
      final scrollView = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );
      expect(
        scrollView.physics,
        isA<BouncingScrollPhysics>(),
      );
      expect(
        scrollView.controller,
        same(scrollController),
      );
      final sliver = tester.widget<cupertino.CupertinoSliverRefreshControl>(
        find.byKey(
          key,
          skipOffstage: false,
        ),
      );
      expect(
        sliver.refreshTriggerPullDistance,
        80,
      );
      expect(
        sliver.refreshIndicatorExtent,
        54,
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, 340),
      );
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 150,
        ),
      );
      expect(requests, 1);
      expect(
        find.byType(material.RefreshProgressIndicator),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoActivityIndicator),
        findsNothing,
      );

      result.complete();
      await tester.pumpAndSettle();
      expect(
        find.byType(material.RefreshProgressIndicator),
        findsNothing,
      );
    },
    variant: android,
  );

  testWidgets(
    'Custom sliver indicator builder and scroll physics stay in place',
    (tester) async {
      final refresh = cupertino.CupertinoSliverRefreshControl(
        builder:
            (
              context,
              mode,
              pulledExtent,
              triggerDistance,
              indicatorExtent,
            ) {
              return const Text('Custom indicator');
            },
      );
      const physics = BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
      final view = CustomScrollView(
        physics: physics,
        slivers: [
          refresh,
          const SliverToBoxAdapter(
            child: Text('List'),
          ),
        ],
      );
      final adapted = view.ui as CustomScrollView;
      expect(
        adapted.physics,
        same(physics),
      );
      expect(
        adapted.slivers.first,
        same(refresh),
      );

      await tester.pumpWidget(
        material.MaterialApp(
          home: adapted,
        ),
      );
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, 40),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: android,
  );
}
