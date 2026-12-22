import 'dart:convert';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/catalog_repository.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/demo_hub_app.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/home_floating_controls.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/hub_catalog.dart'
    show
        builderDemoGroup,
        carouselDemoGroup,
        demoDirectoryGroup,
        flutterOnlyDemoGroup,
        flutterSectionNames,
        hubDirectoryDemos,
        platformChannelDemoGroup,
        stateManagementDemoGroup,
        wrappedWidgetGroup;
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证 Demo 目录的开屏衔接、搜索和结果显示。

// 验证开屏移除、目录搜索/最近使用、全局外观及离线 API 契约。
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(
      const Duration(
        milliseconds: 500,
      ),
    );
    await tester.pump();
  }

  Future<void> launch(
    WidgetTester tester, {
    JobsDemoSettings? settings,
  }) async {
    await tester.pumpWidget(
      DemoHubApp(
        settings: settings ?? JobsDemoSettings(),
        repository: CatalogRepository(
          client: MockClient((_) async => http.Response('{}', 503)),
        ),
        splashDuration: const Duration(
          milliseconds: 100,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(
      const Duration(
        milliseconds: 101,
      ),
    );
    await settle(tester);
  }

  testWidgets(
    '开屏结束替换为目录，搜索独占并能清空恢复',
    (tester) async {
      await launch(tester);
      expect(
        find.byKey(const ValueKey('splash')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('demo-home')),
        findsOneWidget,
      );
      expect(
        Navigator.of(tester.element(find.byKey(const ValueKey('demo-home'))))
            .canPop(),
        isFalse,
      );
      expect(
        find.byKey(const ValueKey('hub-search')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('home-jobs-icon')),
        findsOneWidget,
      );
      final more = find.byKey(const ValueKey('hub-menu'));
      final menuScale = JobsDemoScale.of(tester.element(more));
      await tester.tap(more);
      await settle(tester);
      final panel = find.byKey(const ValueKey('hub-function-panel'));
      expect(
        tester.getRect(panel).right,
        closeTo(
          tester.getRect(more).right,
          .01,
        ),
      );
      expect(
        tester.getRect(panel).top,
        closeTo(
          tester.getRect(more).bottom + menuScale.height(4),
          .01,
        ),
      );
      for (final key in ['floating-clock', 'floating-press', 'floating-spin']) {
        expect(
          find.byKey(ValueKey(key)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: panel,
          matching: find.byType(InkWell),
        ),
        findsNWidgets(3),
      );
      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        for (final title in ['搜索 Demo', '全部收缩', '设置']) {
          expect(
            find.bySemanticsLabel(title),
            findsOneWidget,
          );
        }
      } finally {
        semantics.dispose();
      }
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(panel, findsNothing);
      await tester.tap(more);
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        'unmatched-function-1429',
      );
      await settle(tester);
      expect(
        find.text('没有匹配的功能'),
        findsOneWidget,
      );
      expect(
        find.byKey(const PageStorageKey('demo-list')),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(FilledButton, '清空搜索'));
      await settle(tester);
      expect(
        find.byKey(const PageStorageKey('demo-list')),
        findsNothing,
      );
      expect(
        find.text('没有搜索历史'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, '取消'));
      await settle(tester);
      expect(
        find.byKey(const PageStorageKey('demo-list')),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '搜索高亮标题并跟随主题，结果沿用目录副标题',
    (tester) async {
      final settings = JobsDemoSettings(
        themeMode: ThemeMode.light,
      );
      addTearDown(settings.dispose);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await launch(
        tester,
        settings: settings,
      );
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);

      final field = find.byKey(const ValueKey('hub-search'));
      final result = find.text('CustomPaint / CustomPainter');
      void expectTitleMatches(Color background) {
        final title = tester.widget<Text>(result);
        final spans = (title.textSpan as TextSpan).children!.cast<TextSpan>();
        expect(
          spans.map((span) => span.text),
          [
            'CustomPaint',
            ' / ',
            'CustomPaint',
            'er',
          ],
        );
        for (final index in [0, 2]) {
          expect(
            spans[index].style?.color,
            Colors.white,
          );
          expect(
            spans[index].style?.backgroundColor,
            background,
          );
        }
        expect(
          spans[1].style,
          isNull,
        );
        expect(
          spans[3].style,
          isNull,
        );
      }

      await tester.enterText(field, '  customPAINT  ');
      await settle(tester);
      expectTitleMatches(const Color(0xFF927000));
      settings.setThemeMode(ThemeMode.dark);
      await settle(tester);
      expectTitleMatches(const Color(0xFF616161));
      settings.setThemeMode(ThemeMode.system);
      await settle(tester);
      expectTitleMatches(const Color(0xFF616161));
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await settle(tester);
      expectTitleMatches(const Color(0xFF927000));

      await tester.enterText(field, '原生控件');
      await settle(tester);
      expect(
        find.byType(ListTile),
        findsWidgets,
      );
      expect(
        find.text('Flutter 原生控件'),
        findsNothing,
      );
      await tester.enterText(field, '个人资料编辑');
      await settle(tester);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, '个人资料编辑'),
          matching: find.text(
            'LGOEditProfileDemoVC · JobsSwiftParityEditProfileDemoVC',
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('清空搜索'));
      await settle(tester);
      expect(
        find.text('没有搜索历史'),
        findsOneWidget,
      );
      expect(result, findsNothing);
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    'Swift Label 两个入口打开各自独立预览',
    (tester) async {
      await launch(tester);
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      final search = find.byKey(const ValueKey('hub-search'));
      await tester.enterText(
        search,
        'JobsLabelRotationDemoVC',
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, 'UILabel 文字旋转'));
      await settle(tester);
      final rotated = tester.widget<RotatedBox>(
        find.byKey(const ValueKey('label-rotation-preview')),
      );
      expect(rotated.quarterTurns, -1);
      await tester.binding.handlePopRoute();
      await settle(tester);
      await tester.enterText(search, 'JobsBulletTextDemoVC');
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, '带小圆点文本及对齐'));
      await settle(tester);
      expect(
        find.textContaining('Your deposit'),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '旧布局中的原生滚动条目合为一个子组，首页和 UIScrollView 搜索都能打开首例',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': [flutterOnlyDemoGroup],
        'hub.layout.entries': [
          'native-widget-list-view',
          'native-widget-center',
          'native-widget-grid-view',
          'native-widget-refresh-indicator',
        ],
      });
      await launch(tester);
      expect(find.text('原生滚动组件'), findsOneWidget);
      final row = find.byKey(
        const ValueKey('demo-native-widget-single-child-scroll-view'),
      );
      final view = find.byKey(
        const ValueKey('single-child-scroll-view-example'),
      );
      expect(row, findsNothing);
      await tester.tap(find.text('原生滚动组件'));
      await settle(tester);
      await tester.ensureVisible(row);
      await tester.tap(row);
      await settle(tester);
      expect(view, findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(row, findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);

      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        'UIScrollView',
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, 'SingleChildScrollView'));
      await settle(tester);
      expect(view, findsOneWidget);
    },
  );

  testWidgets(
    '首页展开 Builder 教学并打开独立示例',
    (tester) async {
      await launch(tester);
      final group = find.byKey(const ValueKey('group-$builderDemoGroup'));
      final list = find.descendant(
        of: find.byType(ReorderableListView),
        matching: find.byType(Scrollable),
      ).first;
      await tester.scrollUntilVisible(
        group,
        400,
        scrollable: list,
        maxScrolls: 60,
      );
      await tester.tap(
        find.descendant(of: group, matching: find.text(builderDemoGroup)),
      );
      await settle(tester);
      final entry = find.descendant(
        of: group,
        matching: find.widgetWithText(ListTile, 'Builder'),
      );
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await settle(tester);
      await tester.tap(find.text('打开底部面板'));
      await settle(tester);
      expect(find.text('已找到当前 Scaffold'), findsOneWidget);
    },
  );

  testWidgets(
    '功能组打开状态管理，既有界面示例仍可浏览',
    (tester) async {
      final settings = JobsDemoSettings(
        themeMode: ThemeMode.light,
      );
      await launch(
        tester,
        settings: settings,
      );
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        '状态管理',
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, '状态管理').first);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('demo-theme-action')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('demo-description-action')));
      await settle(tester);
      expect(
        find.byKey(const ValueKey('demo-description-page')),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      final home = find.byKey(const ValueKey('demo-home'));
      expect(
        Theme.of(tester.element(home)).brightness,
        Brightness.dark,
      );
      await tester.tap(find.byTooltip('打开菜单'));
      await settle(tester);
      await tester.tap(find.text('既有界面示例'));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        '侧滑菜单',
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, '侧滑菜单').first);
      await settle(tester);
      expect(
        find.text('菜单宽度'),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
      settings.dispose();
    },
  );

  testWidgets(
    'GetX 子项经专题列表打开，旧置顶和搜索归到专题',
    (tester) async {
      const firstChild = 'legacy-complete-129';
      const getx = ValueKey('demo-getx');
      const list = ValueKey('demo-collection-list');
      SharedPreferences.setMockInitialValues({
        'hub.layout.pinned': [firstChild, 'legacy-complete-153'],
      });
      await launch(tester);
      expect(
        find.byKey(getx),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('demo-$firstChild')),
        findsNothing,
      );

      await tester.tap(find.byKey(getx));
      await settle(tester);
      final child = find.byKey(const ValueKey('collection-$firstChild'));
      expect(
        find.byKey(list),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: child,
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      await tester.tap(child);
      await settle(tester);
      expect(
        find.byKey(list),
        findsNothing,
      );
      expect(
        find.byType(FloatingActionButton),
        findsOneWidget,
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      expect(
        find.text('当前计数：1'),
        findsOneWidget,
      );

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(
        find.byKey(list),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(
        find.byKey(getx),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        'GetX依赖绑定启动',
      );
      await settle(tester);
      expect(
        find.widgetWithText(ListTile, 'GetX'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(ListTile, 'GetX依赖绑定启动'),
        findsNothing,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '原生互通分组可展开并打开三种通道的场景页',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': [platformChannelDemoGroup],
        'hub.layout.collapsed': [platformChannelDemoGroup],
      });
      await launch(tester);

      final channelGroup = find.byKey(
        const ValueKey('group-$platformChannelDemoGroup'),
      );
      expect(
        find.text('BasicMessageChannel'),
        findsNothing,
      );
      await tester.tap(
        find.descendant(
          of: channelGroup,
          matching: find.text(platformChannelDemoGroup),
        ),
      );
      await settle(tester);

      for (final title in [
        'BasicMessageChannel',
        'EventChannel',
        'MethodChannel',
      ]) {
        final row = find.descendant(
          of: channelGroup,
          matching: find.text(title),
        );
        await tester.tap(row);
        await settle(tester);
        expect(
          find.text('Flutter 打开 iOS 原生页'),
          findsOneWidget,
        );
        expect(
          find.text('iOS 原生推入整页 Flutter'),
          findsOneWidget,
        );
        expect(
          find.text('iOS 原生页内嵌 Flutter 元素'),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await settle(tester);
      }
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '首页项目来源副标题与世界时钟骨架导航，返回不写Demo最近',
    (tester) async {
      await launch(tester);
      expect(
        find.text('JobsFlutterBaseConfigDemo'),
        findsOneWidget,
      );
      final clock = find.byKey(const ValueKey('floating-clock'));
      final position = tester.getTopLeft(clock);
      final clockContext = tester.element(clock);
      final clockScale = JobsDemoScale.of(clockContext);
      final firstGroup = find.byKey(const ValueKey('group-微应用与容器技术学习'));
      expect(
        position.dx,
        closeTo(
          MediaQuery.paddingOf(clockContext).left + clockScale.width(15),
          .01,
        ),
      );
      expect(
        position.dy,
        lessThanOrEqualTo(tester.getTopLeft(firstGroup).dy),
      );
      await tester.tap(clock);
      await settle(tester);
      expect(
        find.byKey(const ValueKey('world-clock-page')),
        findsOneWidget,
      );
      expect(
        find.text('世界时钟'),
        findsOneWidget,
      );
      expect(
        tester.getCenter(find.text('世界时钟')).dx,
        closeTo(tester.getCenter(find.byType(AppBar)).dx, 1),
      );
      expect(
        find.text('当前时区'),
        findsOneWidget,
      );
      expect(clock, findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('hub.recent'),
        isNull,
      );
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(
        find.byKey(const ValueKey('demo-home')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(clock),
        position,
      );
      expect(
        prefs.getStringList('hub.recent'),
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '原地长按直接关闭浮钟，重启后从设置恢复',
    (tester) async {
      await launch(tester);
      final clock = find.byKey(const ValueKey('floating-clock'));
      final prefs = await SharedPreferences.getInstance();
      await tester.longPress(clock);
      await settle(tester);
      expect(find.text('隐藏悬浮时间？'), findsNothing);
      expect(find.byKey(const ValueKey('world-clock-page')), findsNothing);
      expect(clock, findsNothing);
      expect(prefs.getBool('hub.showClock'), isFalse);
      expect(find.byKey(const ValueKey('floating-press')), findsOneWidget);
      expect(find.byKey(const ValueKey('floating-spin')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(clock, findsNothing);
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('设置').hitTestable());
      await settle(tester);
      final setting = find.text('悬浮时间按钮');
      await tester.scrollUntilVisible(
        setting,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('hub-settings-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(setting);
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(clock, findsOneWidget);
      expect(prefs.getBool('hub.showClock'), isTrue);
      expect(prefs.getStringList('hub.recent'), isNull);
    },
  );

  final entryArrow = isA<Icon>().having(
    (icon) => icon.icon,
    'icon',
    CupertinoIcons.chevron_right,
  );
  for (final group in const [
    carouselDemoGroup,
    stateManagementDemoGroup,
    platformChannelDemoGroup,
    builderDemoGroup,
    wrappedWidgetGroup,
  ]) {
    testWidgets(
      '首页「$group」所有条目的行尾只显示进入箭头',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'hub.layout.groups': [group],
        });
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await launch(tester);

        final rows = tester
            .widgetList<ListTile>(
              find.descendant(
                of: find.byKey(ValueKey('group-$group')),
                matching: find.byType(ListTile),
              ),
            )
            .where((tile) => tile.key != ValueKey('group-toggle-$group'));
        final entries = hubDirectoryDemos.where(
          (entry) => demoDirectoryGroup(entry) == group,
        );
        expect(entries, isNotEmpty);
        expect(
          rows.map((tile) => tile.key),
          entries.map((entry) => ValueKey('demo-${entry.id}')),
        );
        for (final tile in rows) {
          expect(tile.onTap, isNotNull);
          expect(tile.onLongPress, isNotNull);
          expect(
            tile.trailing,
            isA<ReorderableDelayedDragStartListener>().having(
              (drag) => drag.child,
              'child',
              entryArrow,
            ),
            reason: '${tile.key}',
          );
        }
      },
    );
  }

  testWidgets(
    'Flutter 专属首页只有 13 个组名，逐个进入二级页面不写入最近使用',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': [flutterOnlyDemoGroup],
      });
      await launch(tester);
      final group = find.byKey(const ValueKey('group-$flutterOnlyDemoGroup'));
      final rows = tester
          .widgetList<ListTile>(
            find.descendant(
              of: group,
              matching: find.byType(ListTile),
            ),
          )
          .where(
            (tile) =>
                tile.key !=
                const ValueKey('group-toggle-$flutterOnlyDemoGroup'),
          )
          .toList();
      expect(rows, hasLength(13));
      expect(
        rows.map((row) => (row.title as Text).data),
        flutterSectionNames,
      );
      for (final row in rows) {
        expect(row.subtitle, isNull);
        expect(row.trailing, entryArrow);
        final target = find.byKey(row.key!);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await settle(tester);
        final section = (row.title as Text).data!;
        final list = find.byKey(ValueKey('flutter-section-list-$section'));
        expect(list, findsOneWidget);
        final first = hubDirectoryDemos.firstWhere(
          (entry) =>
              entry.group == section &&
              demoDirectoryGroup(entry) == flutterOnlyDemoGroup,
        );
        expect(
          find.descendant(
            of: list,
            matching: find.byKey(ValueKey('demo-${first.id}')),
          ),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(group, findsOneWidget);
      }
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('hub.recent'), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '轮播图长按行尾箭头可调整顺序，不弹出正文菜单',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': [carouselDemoGroup],
      });
      await launch(tester);
      const first = 'legacy-complete-173';
      const second = 'wrapped-widget-bannercarousel';
      final arrow = find.descendant(
        of: find.byKey(const ValueKey('demo-$first')),
        matching: find.byIcon(CupertinoIcons.chevron_right),
      );
      final target = find.byKey(const ValueKey('demo-$second'));
      final start = tester.getCenter(arrow);
      final distance = tester.getCenter(target).dy - start.dy;
      final drag = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 600));
      for (var step = 0; step < 6; step++) {
        await drag.moveBy(Offset(0, distance / 6));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 400));
      await drag.up();
      await settle(tester);
      expect(find.text('源码位置'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('hub.layout.entries')?.take(2),
        [second, first],
      );
    },
  );

  testWidgets(
    '窄屏目录、置顶和最近使用都能进入 Demo',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': ['Flutter 专属 Demo'],
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await launch(tester);

      final home = find.byKey(const ValueKey('demo-home'));
      final row = find.byKey(const ValueKey('demo-native-widget-center'));
      final destination = find.byKey(const ValueKey('center-example'));
      final prefs = await SharedPreferences.getInstance();
      final pinned = find.byKey(const ValueKey('group-@pinned'));
      final section = find.byKey(
        const ValueKey('flutter-section-list-Flutter 原生控件'),
      );

      Future<void> openAndReturn(Finder target, Finder parent) async {
        expect(
          target.hitTestable(),
          findsOneWidget,
        );
        await tester.tap(target);
        await settle(tester);
        expect(destination, findsOneWidget);
        expect(home, findsNothing);
        expect(
          prefs.getStringList('hub.recent'),
          ['native-widget-center'],
        );
        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(parent, findsOneWidget);
        expect(destination, findsNothing);
      }

      expect(row, findsNothing);
      await tester.tap(find.text('Flutter 原生控件'));
      await settle(tester);
      await openAndReturn(row, section);
      expect(pinned, findsNothing);
      await openAndReturn(
        find
            .descendant(
              of: row,
              matching: find.byType(Icon),
            )
            .last,
        section,
      );
      await tester.longPress(row);
      await settle(tester);
      expect(
        find.text('源码位置'),
        findsOneWidget,
      );
      expect(find.text('复制运行命令'), findsOneWidget);
      await tester.tap(find.text('置顶'));
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      await openAndReturn(
        find.descendant(
          of: pinned,
          matching: row,
        ),
        home,
      );

      await tester.tap(find.byTooltip('打开菜单'));
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, '最近使用'));
      await settle(tester);
      final recent = find.byKey(const ValueKey('group-@recent'));
      final recentTile = tester.widget<ListTile>(row);
      expect(recentTile.trailing, entryArrow);
      await openAndReturn(
        find.descendant(
          of: recent,
          matching: row,
        ),
        home,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '首页轮播图组统一显示六项并记住展开状态',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': ['轮播图'],
        'hub.layout.collapsed': ['轮播图'],
      });
      await launch(tester);

      final group = find.byKey(const ValueKey('group-轮播图'));
      final header = find.byKey(const ValueKey('group-toggle-轮播图'));
      final rows = find.descendant(
        of: group,
        matching: find.byWidgetPredicate((widget) {
          final key = widget.key;
          return widget is ListTile &&
              key is ValueKey<String> &&
              key.value.startsWith('demo-');
        }),
      );
      expect(rows, findsNothing);

      await tester.tap(header);
      await settle(tester);
      expect(
        tester.widgetList<ListTile>(rows).map((tile) => tile.key),
        const [
          ValueKey('demo-legacy-complete-173'),
          ValueKey('demo-wrapped-widget-bannercarousel'),
          ValueKey('demo-legacy-complete-156'),
          ValueKey('demo-legacy-complete-155'),
          ValueKey('demo-ui-avatar-history'),
          ValueKey('demo-ui-parity-29'),
        ],
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('hub.layout.collapsed'),
        isNot(contains('轮播图')),
      );

      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(
        rows,
        findsNWidgets(6),
      );

      await tester.tap(
        find.byKey(const ValueKey('demo-wrapped-widget-bannercarousel')),
      );
      await settle(tester);
      expect(
        find.byKey(const ValueKey('local-photos')),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '搜索历史与无结果空态在键盘上方共享页面中心轴',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      tester.view.viewInsets = const FakeViewPadding(
        bottom: 320,
      );
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      await launch(tester);
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);

      void expectCentered(String title) {
        final page = tester.getRect(
          find.byKey(const ValueKey('hub-search-page')),
        );
        final empty = find.byType(JobsEmptyState);
        expect(
          tester.getRect(empty).width,
          closeTo(page.width, .01),
        );
        for (final content in [
          find.descendant(
            of: empty,
            matching: find.byIcon(Icons.inbox_outlined),
          ),
          find.text(title),
          find.descendant(
            of: empty,
            matching: find.text('搜索功能'),
          ),
          find.descendant(
            of: empty,
            matching: find.byType(FilledButton),
          ),
        ]) {
          for (final element in content.evaluate()) {
            final finder = find.byElementPredicate((value) => value == element);
            expect(
              tester.getCenter(finder).dx,
              closeTo(
                page.center.dx,
                .01,
              ),
            );
          }
        }
      }

      expectCentered('没有搜索历史');
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        'unmatched-1429',
      );
      await settle(tester);
      expectCentered('没有匹配的功能');
      // 横屏和大字压缩垂直空间时，内容仍居中且可以滚到重载动作。
      tester.view.physicalSize = const Size(874, 402);
      tester.view.viewInsets = const FakeViewPadding(
        bottom: 180,
      );
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await settle(tester);
      expectCentered('没有匹配的功能');
      final reload = find.widgetWithText(FilledButton, '重新加载');
      await tester.ensureVisible(reload);
      expect(
        reload.hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('清空搜索'));
      await settle(tester);
      expectCentered('没有搜索历史');
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '搜索历史逐条图标删除，清空须经左侧按钮确认',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.history': ['Flutter', 'UIKit'],
      });
      await launch(tester);
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);

      final delete = find.descendant(
        of: find.widgetWithText(ListTile, 'UIKit'),
        matching: find.widgetWithIcon(IconButton, Icons.delete_outline),
      );
      expect(
        tester.widget<IconButton>(delete).tooltip,
        '删除 UIKit',
      );
      await tester.tap(delete);
      await settle(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('hub.history'),
        ['Flutter'],
      );

      final dialog = find.byType(AlertDialog);
      final clear = find.descendant(
        of: dialog,
        matching: find.text('清空'),
      );
      final cancel = find.descendant(
        of: dialog,
        matching: find.text('取消'),
      );
      await tester.tap(find.widgetWithText(TextButton, '清空历史'));
      await settle(tester);
      expect(
        tester.getCenter(clear).dx,
        lessThan(tester.getCenter(cancel).dx),
      );
      await tester.tap(cancel);
      await settle(tester);
      expect(
        prefs.getStringList('hub.history'),
        ['Flutter'],
      );

      await tester.tap(find.widgetWithText(TextButton, '清空历史'));
      await settle(tester);
      await tester.tap(clear);
      await settle(tester);
      expect(
        prefs.getStringList('hub.history'),
        isEmpty,
      );
      expect(
        find.text('没有搜索历史'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    '侧滑菜单设置半开全开，最近空态可恢复且移除收藏',
    (tester) async {
      await launch(tester);
      await tester.tap(find.byTooltip('打开菜单'));
      await settle(tester);
      expect(
        find.text('收藏'),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(ListTile, '最近使用'));
      await settle(tester);
      expect(
        find.text('尚无浏览记录'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('hub-search')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('hub-search')),
        'calendar',
      );
      await settle(tester);
      expect(
        find.text('日历选择'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(
        find.text('尚无浏览记录'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, '全部功能'));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('设置').hitTestable());
      await settle(tester);
      await tester.scrollUntilVisible(
        find.widgetWithText(SwitchListTile, '侧滑菜单'),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('hub-settings-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.widgetWithText(SwitchListTile, '侧滑菜单')),
        alignment: .5,
      );
      await tester.tap(find.widgetWithText(SwitchListTile, '侧滑菜单'));
      await settle(tester);
      expect(
        find.text('全开'),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(
        tester.widget<JobsSideMenu>(find.byType(JobsSideMenu)).fullWidth,
        isTrue,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '十语与三种主题在目录中切换，无本地化断言',
    (tester) async {
      final settings = JobsDemoSettings();
      await launch(
        tester,
        settings: settings,
      );
      for (final locale in jobsDemoLocales) {
        settings.setLocale(locale);
        for (final mode in ThemeMode.values) {
          settings.setThemeMode(mode);
          await settle(tester);
          expect(
            tester.takeException(),
            isNull,
            reason: '$locale / $mode',
          );
          expect(
            find.text(JobsDemoStrings(locale).text('功能实验室')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('demo-home')),
            findsOneWidget,
          );
        }
      }
    },
  );

  testWidgets(
    'iOS下拉目录跟手但位移有界，松手回弹，两种刷新样式一致',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final settings = JobsDemoSettings();
      await launch(
        tester,
        settings: settings,
      );
      final list = find.byKey(const PageStorageKey('demo-list'));
      for (final style in JobsRefreshStyle.values) {
        settings.setRefreshStyle(style);
        await settle(tester);
        final scrollable = find
            .descendant(
              of: list,
              matching: find.byType(Scrollable),
            )
            .first;
        final position = tester.state<ScrollableState>(scrollable).position;
        final header = find.byKey(const ValueKey('group-toggle-微应用与容器技术学习'));
        final originalTop = tester.getTopLeft(header).dy;
        final drag = await tester.startGesture(
          tester.getTopLeft(list) + const Offset(100, 160),
        );
        await drag.moveBy(const Offset(0, 600));
        await tester.pump(
          const Duration(
            milliseconds: 100,
          ),
        );
        await drag.moveBy(const Offset(0, 600));
        await tester.pump(
          const Duration(
            milliseconds: 100,
          ),
        );
        final pulled = position.minScrollExtent - position.pixels;
        expect(
          pulled,
          greaterThan(30),
          reason: style.name,
        );
        expect(
          pulled,
          lessThanOrEqualTo(120.01),
          reason: style.name,
        );
        expect(
          tester.getTopLeft(header).dy,
          closeTo(
            originalTop + pulled,
            .01,
          ),
          reason: style.name,
        );
        await drag.up();
        await settle(tester);
        await tester.pump(
          const Duration(
            seconds: 1,
          ),
        );
        expect(
          position.pixels,
          closeTo(position.minScrollExtent, .5),
        );
        expect(
          tester.takeException(),
          isNull,
        );
      }
    },
  );

  testWidgets(
    '搜索打开功能计入最近，去重并跨重启恢复，行菜单没有收藏',
    (tester) async {
      Future<void> openCalendar() async {
        await tester.tap(find.byKey(const ValueKey('hub-menu')));
        await settle(tester);
        await tester.tap(find.text('搜索 Demo'));
        await settle(tester);
        await tester.enterText(
          find.byKey(const ValueKey('hub-search')),
          'calendar',
        );
        await settle(tester);
        await tester.tap(find.text('日历选择'));
        await settle(tester);
        await tester.binding.handlePopRoute();
        await settle(tester);
        await tester.tap(find.widgetWithText(TextButton, '取消'));
        await settle(tester);
      }

      await launch(tester);
      await openCalendar();
      await openCalendar();
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('hub.recent'),
        ['calendar'],
      );
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      await tester.tap(find.byTooltip('打开菜单'));
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, '最近使用'));
      await settle(tester);
      expect(
        find.text('日历选择'),
        findsOneWidget,
      );
      await tester.longPress(find.byKey(const ValueKey('demo-calendar')));
      await settle(tester);
      expect(
        find.text('收藏'),
        findsNothing,
      );
      expect(
        find.text('源码位置'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '置顶进入独立顶部组，取消置顶返回原组且搜索不暴露悬浮层',
    (tester) async {
      await launch(tester);
      const key = ValueKey('demo-parity-micro-bridge');
      await tester.longPress(find.byKey(key));
      await settle(tester);
      await tester.tap(find.text('置顶').last);
      await settle(tester);
      expect(
        find.byKey(const ValueKey('group-@pinned')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('group-@pinned')),
          matching: find.byKey(key),
        ),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList('hub.layout.pinned'),
        isNotEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('搜索 Demo'));
      await settle(tester);
      expect(
        tester
            .widget<HomeFloatingControls>(
              find.byType(
                HomeFloatingControls,
                skipOffstage: false,
              ),
            )
            .active,
        isFalse,
      );
      await tester.binding.handlePopRoute();
      await settle(tester);
      await tester.longPress(find.byKey(key));
      await settle(tester);
      await tester.tap(find.text('取消置顶').last);
      await settle(tester);
      expect(
        find.byKey(const ValueKey('group-@pinned')),
        findsNothing,
      );
      expect(
        find.byKey(key),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '长按组头拖动保留落点，关闭记忆后重启恢复',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'hub.layout.groups': ['微应用与容器技术学习', '数据库'],
        'hub.layout.collapsed': ['微应用与容器技术学习', '数据库'],
      });
      await launch(tester);
      final firstGroup = find.byKey(const ValueKey('group-微应用与容器技术学习'));
      expect(
        find.descendant(
          of: firstGroup,
          matching: find.byType(PopupMenuButton<String>),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: firstGroup,
          matching: find.byType(ReorderableDelayedDragStartListener),
        ),
        findsOneWidget,
      );
      final first = tester.getCenter(
        find.byKey(const ValueKey('group-reorder-微应用与容器技术学习')),
      );
      final second = tester.getCenter(
        find.byKey(const ValueKey('group-reorder-数据库')),
      );
      final drag = await tester.startGesture(first);
      await tester.pump(
        const Duration(
          milliseconds: 600,
        ),
      );
      await drag.moveBy(const Offset(0, 12));
      await tester.pump(
        const Duration(
          milliseconds: 100,
        ),
      );
      await drag.moveTo(second + const Offset(0, 65));
      await tester.pump(
        const Duration(
          milliseconds: 400,
        ),
      );
      await drag.up();
      await settle(tester);
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('hub.layout.groups');
      expect(saved, isNotEmpty);
      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await settle(tester);
      await tester.tap(find.text('设置').hitTestable());
      await settle(tester);
      await tester.scrollUntilVisible(
        find.widgetWithText(SwitchListTile, '记住列表布局'),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('hub-settings-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.widgetWithText(SwitchListTile, '记住列表布局')),
        alignment: .5,
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(SwitchListTile, '记住列表布局'));
      await settle(tester);
      expect(
        prefs.getStringList('hub.layout.groups'),
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(
        find.byTooltip('置顶'),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('group-微应用与容器技术学习')),
        findsOneWidget,
      );
      expect(
        prefs.getBool('hub.rememberLayout'),
        isFalse,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  test(
    '目录解析失败回退，恢复后重新读服务；写入请求有JSON值',
    () async {
      var reads = 0;
      final requests = <http.Request>[];
      final repo = CatalogRepository(
        client: MockClient((request) async {
          requests.add(request);
          if (request.method == 'PUT') return http.Response('', 204);
          reads++;
          return reads == 1
              ? http.Response('invalid json', 200)
              : http.Response(
                  '{'
                  '"ids":["menu","clock"]'
                  '}',
                  200,
                );
        }),
      );
      addTearDown(repo.close);
      expect(
        await repo.loadOrder(),
        isNull,
      );
      expect(
        await repo.loadOrder(),
        ['menu', 'clock'],
      );
      await repo.savePreference(
        'recent',
        ['clock'],
      );
      expect(
        requests.last.method,
        'PUT',
      );
      expect(
        jsonDecode(requests.last.body),
        {
          'value': ['clock'],
        },
      );
    },
  );

  testWidgets(
    '全局主题语言刷新样式变化均请求服务，离线仍更新本地',
    (tester) async {
      final settings = JobsDemoSettings();
      final requests = <http.Request>[];
      final repository = CatalogRepository(
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('', 503);
        }),
      );
      addTearDown(repository.close);
      await tester.pumpWidget(
        DemoHubApp(
          settings: settings,
          repository: repository,
          splashDuration: Duration.zero,
        ),
      );
      await settle(tester);
      await settle(tester);
      settings.setThemeMode(ThemeMode.dark);
      settings.setLocale(const Locale('en'));
      settings.setRefreshStyle(JobsRefreshStyle.jobs);
      await settle(tester);
      final keys = requests
          .where((request) => request.method == 'PUT')
          .map((request) => request.url.pathSegments.last)
          .toSet();
      expect(
        keys,
        containsAll(['theme', 'locale', 'refreshStyle']),
      );
      expect(
        settings.refreshStyle,
        JobsRefreshStyle.jobs,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}
