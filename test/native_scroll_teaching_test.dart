import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/hub_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/native_scroll_teaching_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart'
    as single_child_scroll_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListView线性滚动列表/list_view_demo.dart'
    as list_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@GridView网格滚动列表/grid_view_demo.dart'
    as grid_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@PageView整页滑动/page_view_demo.dart'
    as page_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListWheelScrollView滚轮选择/list_wheel_scroll_view_demo.dart'
    as list_wheel_scroll_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@CustomScrollView组合滚动/custom_scroll_view_demo.dart'
    as custom_scroll_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@NestedScrollView嵌套滚动/nested_scroll_view_demo.dart'
    as nested_scroll_view;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@RefreshIndicator原生下拉刷新/refresh_indicator_demo.dart'
    as refresh_indicator;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：检查原生滚动子组、独立 main 和每种滚动方式的可见结果。

void main() {
  final launchers = {
    'SingleChildScrollView': single_child_scroll_view.main,
    'ListView': list_view.main,
    'GridView': grid_view.main,
    'PageView': page_view.main,
    'ListWheelScrollView': list_wheel_scroll_view.main,
    'CustomScrollView': custom_scroll_view.main,
    'NestedScrollView': nested_scroll_view.main,
    'RefreshIndicator': refresh_indicator.main,
  };

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('原生滚动按教学顺序归入 Flutter 专属 Demo，保留已有 ID', () {
    final entries = hubDirectoryDemos.where(
      (entry) => demoDirectorySection(entry) == nativeScrollSection,
    );
    expect(entries.map((entry) => entry.title), launchers.keys);
    expect(entries.map(demoDirectoryGroup), everyElement(flutterOnlyDemoGroup));
    expect(
      entries.map((entry) => entry.id),
      containsAll([
        'native-widget-list-view',
        'native-widget-grid-view',
        'native-widget-page-view',
        'native-widget-refresh-indicator',
      ]),
    );
    for (final entry in entries) {
      expect(
        entry.entryPath,
        contains('Section@Flutter专属Demo/Section@原生滚动组件/'),
      );
      expect(entry.sourcePath, entry.entryPath);
    }
  });

  for (final demo in launchers.entries) {
    testWidgets('${demo.key} 可独立运行并显示说明和主题入口', (tester) async {
      demo.value();
      await tester.pumpAndSettle();
      expect(find.text(demo.key), findsOneWidget);
      expect(
        find.byKey(const ValueKey('demo-description-action')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('demo-theme-action')), findsOneWidget);
    });
  }

  testWidgets('单个子树能横纵滚动，控制器实时显示偏移并驱动首尾跳转', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    single_child_scroll_view.main();
    await tester.pumpAndSettle();
    final view = find.byKey(const ValueKey('single-child-scroll-view-example'));
    final controller = tester.widget<SingleChildScrollView>(view).controller!;
    expect(tester.widget<SingleChildScrollView>(view).child, isA<Column>());
    expect(find.text('offset = 0'), findsOneWidget);

    await tester.drag(view, const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(find.text('offset = ${controller.offset.round()}'), findsOneWidget);
    final offset = controller.offset;
    for (final style in ['iOS风格', 'Android风格']) {
      await tester.tap(find.byKey(const ValueKey('demo-platform-action')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(style));
      await tester.pumpAndSettle();
      expect(controller.positions, hasLength(1));
      expect(controller.offset, offset);
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('终点'));
    await tester.pumpAndSettle();
    expect(controller.offset, controller.position.maxScrollExtent);

    await tester.tap(find.text('横向 · Row'));
    await tester.pumpAndSettle();
    final horizontal = tester.widget<SingleChildScrollView>(view);
    expect(horizontal.scrollDirection, Axis.horizontal);
    expect(horizontal.child, isA<Row>());
    expect(controller.offset, 0);
    await tester.drag(view, const Offset(-160, 0));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    await tester.tap(find.text('起点'));
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
    await tester.tap(find.byKey(const ValueKey('demo-description-action')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('scrollDirection: Axis.horizontal'),
      findsOneWidget,
    );
  });

  for (final title in ['ListView', 'GridView']) {
    testWidgets('$title 在长屏手机内仍能向下浏览', (tester) async {
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      launchers[title]!();
      await tester.pumpAndSettle();
      expect(find.text('01').hitTestable(), findsOneWidget);
      await tester.drag(find.byType(Scrollable), const Offset(0, -220));
      await tester.pumpAndSettle();
      expect(find.text('01').hitTestable(), findsNothing);
    });
  }

  testWidgets('PageView 吸附到第二页并更新页码', (tester) async {
    page_view.main();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('滚轮松手后居中项与显示索引一致', (tester) async {
    list_wheel_scroll_view.main();
    await tester.pumpAndSettle();
    expect(find.text('index = 30'), findsOneWidget);
    await tester.drag(find.byType(ListWheelScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    final label = tester.widget<Text>(
      find.descendant(
        of: find.byType(Chip),
        matching: find.byType(Text),
      ),
    );
    final index = int.parse(label.data!);
    expect(index, greaterThan(30));
    expect(find.text('index = $index'), findsOneWidget);
    await tester.tap(find.text('回到 30'));
    await tester.pumpAndSettle();
    expect(find.text('index = 30'), findsOneWidget);
  });

  testWidgets('CustomScrollView 的网格和列表一起滚动', (tester) async {
    custom_scroll_view.main();
    await tester.pumpAndSettle();
    expect(find.text('G1').hitTestable(), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('G1').hitTestable(), findsNothing);
    expect(find.text('L5').hitTestable(), findsOneWidget);
  });

  testWidgets('嵌套滚动收起共享页头，切换标签后恢复阅读位置', (tester) async {
    nested_scroll_view.main();
    await tester.pumpAndSettle();
    final a = find.byKey(const PageStorageKey<String>('A'));
    expect(find.text('headerSliverBuilder').hitTestable(), findsOneWidget);
    await tester.drag(a, const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(find.text('headerSliverBuilder').hitTestable(), findsNothing);
    final before = tester.getTopLeft(find.text('A6'));
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('B1').hitTestable(), findsOneWidget);
    await tester.drag(
      find.byKey(const PageStorageKey<String>('B')),
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('A6')), before);
  });

  testWidgets('短列表下拉刷新后更换本地内容', (tester) async {
    refresh_indicator.main();
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('D'), findsOneWidget);
  });
}
