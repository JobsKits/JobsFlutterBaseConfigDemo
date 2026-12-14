import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/scroll_interaction_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证轮播、网格和可重排列表的适配。

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const android = TargetPlatformVariant({TargetPlatform.android});

  testWidgets(
    'Fixed carousel retains controller, taps and index changes on iOS',
    (tester) async {
      final controller = material.CarouselController(
        initialItem: 1,
      );
      addTearDown(controller.dispose);
      final taps = <int>[];
      final leading = <int>[];
      final carousel = material.CarouselView(
        controller: controller,
        itemExtent: 180,
        itemSnapping: true,
        onTap: taps.add,
        onIndexChanged: leading.add,
        children: [
          for (var i = 0; i < 8; i++)
            Center(
              child: Text('Card $i'),
            ),
        ],
      );

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Center(
            child: SizedBox(
              width: 240,
              height: 120,
              child: carousel.ui,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(
          cupertino.CupertinoButton,
          'Card 1',
        ),
        findsOneWidget,
      );
      expect(
        find.byType(material.InkWell),
        findsNothing,
      );
      await tester.tap(find.text('Card 1'));
      expect(
        taps,
        [1],
      );

      final moved = controller.animateToItem(
        4,
        duration: const Duration(
          milliseconds: 250,
        ),
        curve: Curves.easeInOut,
      );
      await tester.pumpAndSettle();
      await moved;
      expect(leading.last, 4);
      expect(
        find.widgetWithText(
          cupertino.CupertinoButton,
          'Card 4',
        ),
        findsOneWidget,
      );
    },
    variant: ios,
  );

  testWidgets(
    'Weighted carousel keeps lazy building and loop settings on iOS',
    (tester) async {
      final built = <int>{};
      final taps = <int>[];
      final carousel = material.CarouselView.weightedBuilder(
        flexWeights: const [1, 4, 1],
        itemCount: 100,
        infinite: true,
        itemSnapping: true,
        consumeMaxWeight: false,
        onTap: taps.add,
        itemBuilder: (context, index) {
          built.add(index);
          return Center(
            child: Text('Weighted $index'),
          );
        },
      );

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Center(
            child: SizedBox(
              width: 320,
              height: 110,
              child: carousel.ui,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rendered = tester.widget<material.CarouselView>(
        find.byType(material.CarouselView),
      );
      expect(
        rendered.flexWeights,
        [1, 4, 1],
      );
      expect(
        rendered.consumeMaxWeight,
        isFalse,
      );
      expect(rendered.infinite, isTrue);
      expect(
        built.length,
        inInclusiveRange(1, 12),
      );
      expect(
        find.widgetWithText(
          cupertino.CupertinoButton,
          'Weighted 1',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Weighted 1'));
      expect(
        taps,
        [1],
      );
    },
    variant: ios,
  );

  testWidgets(
    'Reorderable view keeps drag callbacks, order and scroll controller on iOS',
    (tester) async {
      final items = ['One', 'Two', 'Three'];
      final starts = <int>[];
      final ends = <int>[];
      final moves = <(int, int)>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: StatefulBuilder(
              builder: (context, setState) =>
                  material.ReorderableListView.builder(
                    scrollController: controller,
                    header: const SizedBox(
                      height: 32,
                      child: Text('Header'),
                    ),
                    footer: const SizedBox(
                      height: 32,
                      child: Text('Footer'),
                    ),
                    itemExtent: 60,
                    itemCount: items.length,
                    itemBuilder: (context, index) => Center(
                      key: ValueKey(items[index]),
                      child: Text(items[index]),
                    ),
                    onReorderStart: starts.add,
                    onReorderEnd: ends.add,
                    onReorderItem: (oldIndex, newIndex) {
                      moves.add((oldIndex, newIndex));
                      setState(
                        () => items.insert(
                          newIndex,
                          items.removeAt(oldIndex),
                        ),
                      );
                    },
                  ).ui,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final list = tester.widget<material.ReorderableListView>(
        find.byType(material.ReorderableListView),
      );
      expect(
        list.scrollController,
        same(controller),
      );
      expect(
        find.text('Header'),
        findsOneWidget,
      );
      expect(
        find.text('Footer'),
        findsOneWidget,
      );
      expect(
        find.byType(ReorderableDelayedDragStartListener),
        findsNWidgets(3),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('One')),
      );
      await tester.pump(
        kLongPressTimeout +
            const Duration(
              milliseconds: 20,
            ),
      );
      expect(
        starts,
        [0],
      );
      await gesture.moveBy(const Offset(0, 140));
      await tester.pump(
        const Duration(
          milliseconds: 500,
        ),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        moves,
        [(0, 1)],
      );
      expect(ends, isNotEmpty);
      expect(
        items,
        ['Two', 'One', 'Three'],
      );
      expect(
        tester.getTopLeft(find.text('Two')).dy,
        lessThan(tester.getTopLeft(find.text('One')).dy),
      );
    },
    variant: ios,
  );

  testWidgets(
    'Scroll interactions keep original Material widgets on Android',
    (
      tester,
    ) async {
      final carousel = material.CarouselView(
        itemExtent: 120,
        children: const [Text('Card')],
      );
      final list = material.ReorderableListView(
        onReorderItem: (oldIndex, newIndex) {},
        children: const [
          Text(
            'Row',
            key: ValueKey('row'),
          ),
        ],
      );
      expect(
        carousel.ui,
        same(carousel),
      );
      expect(
        list.ui,
        same(list),
      );
    },
    variant: android,
  );

  testWidgets(
    'Grid tile adapts its overlay and preserves its action on iOS',
    (
      tester,
    ) async {
      var selections = 0;
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Center(
            child: SizedBox(
              width: 260,
              height: 180,
              child: material.GridTile(
                footer: material.GridTileBar(
                  title: const Text('Photo'),
                  subtitle: const Text('Caption'),
                  trailing: material.TextButton(
                    onPressed: () => selections++,
                    child: const Text('Open'),
                  ),
                ),
                child: const Center(
                  child: Text('Asset'),
                ),
              ).ui,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(material.GridTileBar),
        findsNothing,
      );
      expect(
        find.text('Asset'),
        findsOneWidget,
      );
      expect(
        find.text('Photo'),
        findsOneWidget,
      );
      expect(
        find.text('Caption'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(
          cupertino.CupertinoButton,
          'Open',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Open'));
      expect(selections, 1);
    },
    variant: ios,
  );
}
