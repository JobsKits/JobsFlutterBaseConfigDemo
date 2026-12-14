import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/panel_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证适配后的面板显示及展开行为。

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const android = TargetPlatformVariant({TargetPlatform.android});

  testWidgets(
    'iOS panel keeps controlled state, callbacks and header option',
    (
      tester,
    ) async {
      final callbacks = <(int, bool)>[];
      var expanded = false;
      var headerExpanded = false;
      final panelKey = GlobalKey<State<material.ExpansionPanelList>>();

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          theme: const cupertino.CupertinoThemeData(
            brightness: Brightness.dark,
          ),
          home: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => material.ExpansionPanelList(
                key: panelKey,
                expansionCallback: (index, opens) {
                  callbacks.add((index, opens));
                  setState(() => expanded = opens);
                },
                children: [
                  material.ExpansionPanel(
                    headerBuilder: (context, isExpanded) {
                      headerExpanded = isExpanded;
                      return const Center(
                        child: Text('Header'),
                      );
                    },
                    body: const Text('Body'),
                    isExpanded: expanded,
                  ),
                ],
              ).ui,
            ),
          ),
        ),
      );
      final state = panelKey.currentState;
      expect(state, isNotNull);
      final panelContext = tester.element(find.text('Header'));
      expect(
        material.Theme.of(panelContext).cardColor,
        cupertino.CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          panelContext,
        ),
      );

      await tester.tap(find.text('Header'));
      expect(callbacks, isEmpty);
      await tester.tap(find.byType(material.ExpandIcon));
      await tester.pumpAndSettle();
      expect(
        callbacks,
        [(0, true)],
      );
      expect(headerExpanded, isTrue);
      expect(
        panelKey.currentState,
        same(state),
      );

      await tester.tap(find.byType(material.ExpandIcon));
      await tester.pumpAndSettle();
      expect(
        callbacks,
        [(0, true), (0, false)],
      );
      expect(headerExpanded, isFalse);
    },
    variant: ios,
  );

  testWidgets(
    'iOS radio panel preserves its unique values and callback order',
    (tester) async {
      final alpha = Object();
      final beta = Object();
      final expanded = <Object, bool>{};
      final callbacks = <(int, bool)>[];
      const disabled = cupertino.CupertinoButton(
        onPressed: null,
        child: Text('Disabled action'),
      );

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: SingleChildScrollView(
            child: material.ExpansionPanelList.radio(
              initialOpenPanelValue: alpha,
              expansionCallback: (index, opens) =>
                  callbacks.add((index, opens)),
              children: [
                material.ExpansionPanelRadio(
                  value: alpha,
                  canTapOnHeader: true,
                  headerBuilder: (context, opens) {
                    expanded[alpha] = opens;
                    return const Center(
                      child: Text('Alpha'),
                    );
                  },
                  body: const Text('First body'),
                ),
                material.ExpansionPanelRadio(
                  value: beta,
                  canTapOnHeader: true,
                  headerBuilder: (context, opens) {
                    expanded[beta] = opens;
                    return const Center(
                      child: Text('Beta'),
                    );
                  },
                  body: disabled,
                ),
              ],
            ).ui,
          ),
        ),
      );
      expect(
        expanded,
        {
          alpha: true,
          beta: false,
        },
      );
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      expect(
        expanded,
        {
          alpha: false,
          beta: true,
        },
      );
      expect(
        callbacks,
        [(0, false), (1, true)],
      );
      expect(
        find.byWidget(disabled),
        findsOneWidget,
      );
      expect(disabled.onPressed, isNull);

      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      expect(
        expanded,
        {
          alpha: false,
          beta: false,
        },
      );
      expect(
        callbacks.last,
        (1, false),
      );
    },
    variant: ios,
  );

  testWidgets(
    'iOS grouped slices retain keyed state and animate their gap',
    (
      tester,
    ) async {
      final counter = GlobalKey<_SliceCounterState>();
      final group = GlobalKey<State<material.MergeableMaterial>>();
      var separated = false;

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  cupertino.CupertinoButton(
                    onPressed: () => setState(() => separated = !separated),
                    child: const Text('Toggle gap'),
                  ),
                  material.MergeableMaterial(
                    key: group,
                    hasDividers: true,
                    children: [
                      material.MaterialSlice(
                        key: const ValueKey('first'),
                        child: _SliceCounter(
                          key: counter,
                        ),
                      ),
                      if (separated)
                        const material.MaterialGap(
                          key: ValueKey('gap'),
                          size: 32,
                        ),
                      const material.MaterialSlice(
                        key: ValueKey('second'),
                        child: SizedBox(
                          height: 48,
                          child: Text('Second slice'),
                        ),
                      ),
                    ],
                  ).ui,
                ],
              ),
            ),
          ),
        ),
      );
      final groupState = group.currentState;
      expect(groupState, isNotNull);
      await tester.tap(find.text('Count 0'));
      await tester.pumpAndSettle();
      expect(
        find.text('Count 1'),
        findsOneWidget,
      );
      final before = tester.getTopLeft(find.text('Second slice')).dy;
      final counterState = counter.currentState;

      await tester.tap(find.text('Toggle gap'));
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 60,
        ),
      );
      final during = tester.getTopLeft(find.text('Second slice')).dy;
      await tester.pumpAndSettle();
      final after = tester.getTopLeft(find.text('Second slice')).dy;
      expect(
        during,
        greaterThan(before),
      );
      expect(
        during,
        lessThan(after),
      );
      expect(
        after - before,
        closeTo(32, 1),
      );
      expect(
        counter.currentState,
        same(counterState),
      );
      expect(
        group.currentState,
        same(groupState),
      );
      expect(
        find.text('Count 1'),
        findsOneWidget,
      );
    },
    variant: ios,
  );

  testWidgets(
    'Panel surfaces remain the original Material widget on Android',
    (
      tester,
    ) async {
      const panel = material.ExpansionPanelList();
      const surfaces = material.MergeableMaterial();
      expect(
        panel.ui,
        same(panel),
      );
      expect(
        surfaces.ui,
        same(surfaces),
      );
    },
    variant: android,
  );
}

class _SliceCounter extends StatefulWidget {
  const _SliceCounter({super.key});

  @override
  State<_SliceCounter> createState() => _SliceCounterState();
}

class _SliceCounterState extends State<_SliceCounter> {
  var _count = 0;

  @override
  Widget build(BuildContext context) {
    return cupertino.CupertinoButton(
      onPressed: () => setState(() => _count++),
      child: Text('Count $_count'),
    );
  }
}
