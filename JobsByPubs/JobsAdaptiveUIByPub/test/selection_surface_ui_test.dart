import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/selection_surface_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证选择器、下拉按钮和弹出菜单。

void main() {
  testWidgets(
    'Android picker retains controller, builder, and selection',
    (
      tester,
    ) async {
      final controller = FixedExtentScrollController(
        initialItem: 1,
      );
      final selections = <int>[];
      addTearDown(controller.dispose);
      final picker = cupertino.CupertinoPicker.builder(
        scrollController: controller,
        itemExtent: 42,
        itemBuilder: (context, index) => Center(
          child: Text('项目 $index'),
        ),
        childCount: 4,
        onSelectedItemChanged: selections.add,
      );

      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                height: 250,
                child: picker.ui,
              ),
            ),
          ),
        ),
      );
      final wheel = tester.widget<ListWheelScrollView>(
        find.byType(ListWheelScrollView),
      );
      expect(
        wheel.controller,
        same(controller),
      );
      expect(controller.selectedItem, 1);
      expect(
        find.byType(cupertino.CupertinoPicker),
        findsNothing,
      );

      controller.jumpToItem(2);
      await tester.pumpAndSettle();
      expect(selections.last, 2);
      await tester.tap(find.text('项目 1'));
      await tester.pumpAndSettle();
      expect(controller.selectedItem, 1);
      expect(selections.last, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(controller.hasClients, isFalse);
      void listener() {}
      controller.addListener(listener);
      controller.removeListener(listener);
    },
    variant: _android,
  );

  testWidgets(
    'iOS dropdown distinguishes a null choice from cancellation',
    (
      tester,
    ) async {
      final events = <String>[];
      final dropdown = material.DropdownButton<int>(
        value: 1,
        onTap: () => events.add('打开'),
        onChanged: (value) => events.add('值 $value'),
        items: [
          const material.DropdownMenuItem(
            value: 1,
            child: Text('当前'),
          ),
          material.DropdownMenuItem(
            value: null,
            onTap: () => events.add('选项点击'),
            child: const Text('清空选择'),
          ),
          const material.DropdownMenuItem(
            value: 2,
            enabled: false,
            child: Text('不可选'),
          ),
        ],
      );

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: Center(
              child: dropdown.ui,
            ),
          ),
        ),
      );
      await tester.tap(find.text('当前'));
      await tester.pumpAndSettle();
      final sheet = find.byType(cupertino.CupertinoActionSheet);
      expect(sheet, findsOneWidget);
      expect(
        find.byType(material.DropdownButton<int>),
        findsNothing,
      );
      await tester.tap(find.text('不可选'));
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(
        events,
        ['打开'],
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(
        events,
        ['打开'],
      );

      await tester.tap(find.text('当前'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('清空选择'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(
        events,
        ['打开', '打开', '选项点击', '值 null'],
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'iOS popup keeps opening, choice, and cancel callbacks',
    (
      tester,
    ) async {
      final events = <String>[];
      final observer = _PopupObserver();
      final popup = material.PopupMenuButton<String>(
        tooltip: '操作选单',
        initialValue: 'done',
        routeSettings: const RouteSettings(
          name: '/actions',
        ),
        onOpened: () => events.add('打开'),
        onSelected: (value) => events.add('选中 $value'),
        onCanceled: () => events.add('取消'),
        itemBuilder: (context) => [
          material.CheckedPopupMenuItem<String>(
            value: 'done',
            checked: true,
            onTap: () => events.add('选项点击'),
            child: const Text('完成'),
          ),
          const material.PopupMenuDivider(),
          const material.PopupMenuItem<String>(
            value: 'two',
            enabled: false,
            child: Text('不可选'),
          ),
        ],
        child: const Text('操作'),
      );

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          navigatorObservers: [observer],
          home: cupertino.CupertinoPageScaffold(
            child: Center(
              child: popup.ui,
            ),
          ),
        ),
      );
      await tester.tap(find.text('操作'));
      await tester.pumpAndSettle();
      final sheet = find.byType(cupertino.CupertinoActionSheet);
      expect(sheet, findsOneWidget);
      expect(
        observer.lastPushedRoute,
        '/actions',
      );
      expect(
        find.byIcon(cupertino.CupertinoIcons.check_mark),
        findsOneWidget,
      );
      await tester.tap(find.text('不可选'));
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(
        events,
        ['打开'],
      );

      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      expect(
        events,
        ['打开', '选项点击', '选中 done'],
      );
      await tester.tap(find.text('操作'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        events,
        ['打开', '选项点击', '选中 done', '打开', '取消'],
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'a selection widget already using its target style is reused',
    (tester) async {
      final picker = cupertino.CupertinoPicker(
        itemExtent: 32,
        onSelectedItemChanged: null,
        children: const [Text('项目')],
      );
      final dropdown = material.DropdownButton<int>(
        items: const [
          material.DropdownMenuItem(
            value: 1,
            child: Text('项目'),
          ),
        ],
        onChanged: null,
      );
      final popup = material.PopupMenuButton<String>(
        itemBuilder: (_) => [],
      );
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        expect(
          picker.ui,
          same(picker),
        );
      } else {
        expect(
          dropdown.ui,
          same(dropdown),
        );
        expect(
          popup.ui,
          same(popup),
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

class _PopupObserver extends NavigatorObserver {
  String? lastPushedRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPushedRoute = route.settings.name;
  }
}
