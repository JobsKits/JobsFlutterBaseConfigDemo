import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/disclosure_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证展开内容和上下文菜单的交互。

void main() {
  testWidgets(
    'iOS disclosure retains state, callback, and controller',
    (
      tester,
    ) async {
      final controller = ExpansibleController();
      final changes = <bool>[];
      addTearDown(controller.dispose);

      final source = material.ExpansionTile(
        key: const PageStorageKey('profile'),
        title: const Text('资料'),
        subtitle: const Text('详情'),
        controller: controller,
        initiallyExpanded: true,
        maintainState: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        onExpansionChanged: changes.add,
        children: const [_Counter()],
      );
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: source.ui,
              ),
            ),
          ),
        ),
      );
      expect(controller.isExpanded, isTrue);
      expect(changes, isEmpty);
      expect(
        find.byType(cupertino.CupertinoListTile),
        findsOneWidget,
      );
      expect(
        find.byType(material.ExpansionTile),
        findsNothing,
      );
      expect(
        find.text('详情'),
        findsOneWidget,
      );

      await tester.tap(find.text('计数 0'));
      await tester.pump();
      await tester.tap(find.text('资料'));
      await tester.pumpAndSettle();
      expect(controller.isExpanded, isFalse);
      expect(
        find.text('计数 1'),
        findsNothing,
      );
      expect(
        find.text(
          '计数 1',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      controller.expand();
      await tester.pumpAndSettle();
      expect(
        changes,
        [false, true],
      );
      expect(
        find.text('计数 1'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      controller.collapse();
      expect(
        changes,
        [false, true],
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'disabled iOS disclosure still obeys its external controller',
    (
      tester,
    ) async {
      final controller = ExpansibleController();
      addTearDown(controller.dispose);
      final events = <bool>[];
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: material.ExpansionTile(
                  controller: controller,
                  title: const Text('禁用'),
                  enabled: false,
                  onExpansionChanged: events.add,
                  children: const [_Counter()],
                ).ui,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('禁用'));
      await tester.pumpAndSettle();
      expect(controller.isExpanded, isFalse);
      expect(events, isEmpty);
      expect(
        find.byType(
          _Counter,
          skipOffstage: false,
        ),
        findsNothing,
      );

      controller.expand();
      await tester.pumpAndSettle();
      expect(
        events,
        [true],
      );
      expect(
        find.byType(_Counter),
        findsOneWidget,
      );
      controller.collapse();
      await tester.pumpAndSettle();
      expect(
        events,
        [true, false],
      );
      expect(
        find.byType(
          _Counter,
          skipOffstage: false,
        ),
        findsNothing,
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'Android disclosure retains the Cupertino child and controller',
    (
      tester,
    ) async {
      final controller = ExpansibleController()..expand();
      addTearDown(controller.dispose);
      final source = cupertino.CupertinoExpansionTile(
        title: const Text('Android 展开'),
        controller: controller,
        child: const _Counter(),
      );
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: source.ui,
            ),
          ),
        ),
      );
      final target = tester.widget<material.ExpansionTile>(
        find.byType(material.ExpansionTile),
      );
      expect(
        target.controller,
        same(controller),
      );
      expect(target.maintainState, isTrue);

      await tester.tap(find.text('计数 0'));
      await tester.pump();
      await tester.tap(find.text('Android 展开'));
      await tester.pumpAndSettle();
      expect(controller.isExpanded, isFalse);
      controller.expand();
      await tester.pumpAndSettle();
      expect(
        find.text('计数 1'),
        findsOneWidget,
      );
    },
    variant: _android,
  );

  testWidgets(
    'Android context menu preserves long press and source dismissal',
    (tester) async {
      var invoked = 0;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: cupertino.CupertinoContextMenu(
                  actions: [
                    cupertino.CupertinoContextMenuAction(
                      child: const Text('应用修改'),
                      onPressed: () {
                        invoked++;
                        Navigator.of(context).pop();
                      },
                    ),
                    const cupertino.CupertinoContextMenuAction(
                      child: Text('不可用'),
                    ),
                  ],
                  child: const Text('预览'),
                ).ui,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('预览'));
      await tester.pumpAndSettle();
      expect(
        find.text('应用修改'),
        findsNothing,
      );
      await tester.longPress(find.text('预览'));
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoContextMenu),
        findsNothing,
      );
      expect(
        find.byType(material.ListTile),
        findsNWidgets(2),
      );
      await tester.tap(find.text('不可用'));
      await tester.pumpAndSettle();
      expect(invoked, 0);
      expect(
        find.text('应用修改'),
        findsOneWidget,
      );
      await tester.tap(find.text('应用修改'));
      await tester.pumpAndSettle();
      expect(invoked, 1);
      expect(
        find.text('应用修改'),
        findsNothing,
      );
      expect(
        find.text('预览'),
        findsOneWidget,
      );
    },
    variant: _android,
  );

  testWidgets(
    'effective disclosure and context menu are reused',
    (tester) async {
      const materialTile = material.ExpansionTile(
        title: Text('Material'),
      );
      const cupertinoTile = cupertino.CupertinoExpansionTile(
        title: Text('Cupertino'),
        child: Text('内容'),
      );
      final cupertinoMenu = cupertino.CupertinoContextMenu(
        actions: const [
          cupertino.CupertinoContextMenuAction(
            child: Text('项目'),
          ),
        ],
        child: const Text('预览'),
      );

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        expect(
          cupertinoTile.ui,
          same(cupertinoTile),
        );
        expect(
          cupertinoMenu.ui,
          same(cupertinoMenu),
        );
      } else {
        expect(
          materialTile.ui,
          same(materialTile),
        );
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}

const _android = TargetPlatformVariant({TargetPlatform.android});
const _iOS = TargetPlatformVariant({TargetPlatform.iOS});

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _count++),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text('计数 $_count'),
      ),
    );
  }
}
