import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/input_surface_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证搜索和下拉输入界面的选择及回调。

void main() {
  testWidgets(
    '搜索栏在 iOS 保留输入控制器、提交和尾部动作',
    (tester) async {
      final controller = TextEditingController(
        text: '初始',
      );
      String? changed;
      String? submitted;
      var actions = 0;
      await _mount(
        tester,
        material.SearchBar(
          controller: controller,
          hintText: '查找',
          textInputAction: TextInputAction.search,
          leading: const Icon(material.Icons.search),
          trailing: [
            material.IconButton(
              icon: const Icon(material.Icons.send),
              onPressed: () => actions++,
            ),
          ],
          onChanged: (query) => changed = query,
          onSubmitted: (query) => submitted = query,
        ).ui,
      );

      final field = find.byType(cupertino.CupertinoTextField);
      expect(field, findsOneWidget);
      expect(
        find.byType(material.SearchBar),
        findsNothing,
      );
      expect(
        find.byIcon(cupertino.CupertinoIcons.search),
        findsOneWidget,
      );
      expect(
        tester.widget<cupertino.CupertinoTextField>(field).controller,
        same(controller),
      );
      await tester.enterText(field, '信息');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.tap(find.byIcon(material.Icons.send));
      expect(changed, '信息');
      expect(submitted, '信息');
      expect(actions, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS 搜索区保留查询、异步顺序和建议项选择',
    (tester) async {
      final earlier = Completer<Iterable<Widget>>();
      final later = Completer<Iterable<Widget>>();
      final events = <String>[];
      late material.SearchController controller;
      await _mount(
        tester,
        material.SearchAnchor(
          builder: (context, search) {
            controller = search;
            return cupertino.CupertinoButton(
              onPressed: search.openView,
              child: const Text('打开'),
            );
          },
          viewHintText: '活动搜索',
          viewOnOpen: () => events.add('open'),
          viewOnClose: () => events.add('close'),
          viewOnChanged: events.add,
          suggestionsBuilder: (context, search) {
            return switch (search.text) {
              '先' => earlier.future,
              '后' => later.future,
              _ => const <Widget>[],
            };
          },
        ).ui,
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoPageScaffold),
        findsOneWidget,
      );
      expect(controller.isAttached, isTrue);
      expect(controller.isOpen, isTrue);
      final field = find.byType(cupertino.CupertinoTextField);
      await tester.enterText(field, '先');
      await tester.enterText(field, '后');
      later.complete([
        material.ListTile(
          title: const Text('后来的匹配'),
          onTap: () => controller.closeView('已选'),
        ),
      ]);
      await tester.pump();
      earlier.complete([const Text('过期匹配')]);
      await tester.pump();
      expect(
        find.text('过期匹配'),
        findsNothing,
      );
      expect(
        find.byType(cupertino.CupertinoListTile),
        findsOneWidget,
      );
      await tester.tap(find.text('后来的匹配'));
      await tester.pumpAndSettle();
      expect(controller.text, '已选');
      expect(controller.isOpen, isFalse);
      expect(
        events,
        ['open', '先', '后', 'close'],
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    '自适应搜索控制器可直接打开和关闭 iOS 局部搜索',
    (tester) async {
      final controller = JobsAdaptiveSearchController();
      await _mount(
        tester,
        material.SearchAnchor.bar(
          searchController: controller,
          barHintText: '外部搜索',
          isFullScreen: false,
          suggestionsBuilder: (context, search) => const <Widget>[],
        ).ui,
      );
      expect(controller.isAttached, isTrue);
      controller.openView();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
      expect(
        find.byType(cupertino.CupertinoPageScaffold),
        findsOneWidget,
      );
      controller.closeView('完成');
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(controller.text, '完成');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(controller.isAttached, isFalse);
      controller.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    '现有 SearchController 在 iOS 仍可控制原搜索路由',
    (tester) async {
      final controller = material.SearchController();
      await _mount(
        tester,
        material.SearchAnchor.bar(
          searchController: controller,
          barHintText: '原控制器',
          suggestionsBuilder: (context, search) => const [Text('匹配')],
        ).ui,
      );

      expect(
        find.byType(cupertino.CupertinoTextField),
        findsOneWidget,
      );
      expect(controller.isAttached, isTrue);
      controller.openView();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
      expect(
        find.text('匹配'),
        findsOneWidget,
      );
      controller.closeView('保留');
      await tester.pumpAndSettle();
      expect(controller.text, '保留');
      expect(controller.isOpen, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android 保留 Material 搜索控件及兼容控制器',
    (tester) async {
      final controller = JobsAdaptiveSearchController();
      const bar = material.SearchBar();
      final anchor = material.SearchAnchor.bar(
        searchController: controller,
        suggestionsBuilder: (context, search) => const [Text('匹配')],
      );
      expect(
        bar.ui,
        same(bar),
      );
      expect(
        anchor.ui,
        same(anchor),
      );
      await _mount(tester, anchor.ui);
      expect(controller.isAttached, isTrue);
      controller.openView();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
      controller.closeView('原生');
      await tester.pumpAndSettle();
      expect(controller.text, '原生');
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

Future<void> _mount(WidgetTester tester, Widget widget) => tester.pumpWidget(
  material.MaterialApp(
    home: material.Scaffold(
      body: Center(
        child: SizedBox(
          width: 320,
          child: widget,
        ),
      ),
    ),
  ),
);
