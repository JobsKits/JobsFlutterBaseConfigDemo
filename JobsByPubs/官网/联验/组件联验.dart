// dart format off
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:get/get.dart' show Get, GetMaterialApp;
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:jobs_advanced_list/jobs_advanced_list.dart';
import 'package:jobs_contact_index/jobs_contact_index.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart';
import 'package:jobs_getx/jobs_getx.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:jobs_lab_runtime/jobs_lab_runtime.dart';
import 'package:jobs_media_grid/jobs_media_grid.dart';
import 'package:jobs_media_source_sheet/jobs_media_source_sheet.dart';
import 'package:jobs_platform_lab/jobs_platform_lab.dart';
import 'package:jobs_profile_interactions/jobs_profile_interactions.dart';
import 'package:jobs_refresh_load/jobs_refresh_load.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_safety_get_value/jobs_safety_get_value.dart';
import 'package:material_ui/material_ui.dart';
// dart format on

// 由独立 iOS 应用运行，原生插件和视口使用模拟器实际环境。
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('jobs_platform_lab', (tester) async {
    final data = await JobsPlatformLab.invoke<Map>('capabilities');
    expect(data?['platform'], 'ios');
    for (final key in ['arkit', 'motion', 'accelerometer', 'ble']) {
      expect(data?[key], isA<bool>());
    }
    await mount(tester, Text('platform: ${data?['platform']}'));
    expect(find.text('platform: ios'), findsOneWidget);
  });

  testWidgets('jobs_adaptive_ui', (tester) async {
    expect(useCupertinoUi, isTrue);
    final source = GetMaterialApp(home: const Center(child: Text('适配首页')));
    final shell = source.ui;
    expect(identical(source, shell), isFalse);
    await tester.pumpWidget(shell);
    await tester.pumpAndSettle();
    expect(find.text('适配首页'), findsOneWidget);
    expect(find.byType(Navigator), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == 'CupertinoApp'),
      findsOneWidget,
    );
  });

  testWidgets('jobs_demo_foundation', (tester) async {
    final settings = JobsDemoSettings(themeMode: ThemeMode.light);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      JobsDemoApp(
        settings: settings,
        showSettings: false,
        home: Builder(
          builder: (context) => Text('首页 ${Theme.of(context).brightness.name}'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('首页 light'), findsOneWidget);
    settings.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(find.text('首页 dark'), findsOneWidget);
  });

  testWidgets('jobs_runners', (tester) async {
    await tester.pumpWidget(
      const JobsMaterialRunner(
        Text('独立页面'),
        title: '宿主入口',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('宿主入口'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MaterialApp),
        matching: find.text('独立页面'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('jobs_flutter_utils', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: JobsSmartSafeArea(
          child: SizedBox.expand(key: ValueKey('content')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final view = tester.view;
    final padding = EdgeInsets.fromViewPadding(
      view.padding,
      view.devicePixelRatio,
    );
    expect(padding.top, greaterThan(0));
    expect(padding.bottom, greaterThan(0));
    final actual = tester.getRect(find.byKey(const ValueKey('content')));
    final logical = view.physicalSize / view.devicePixelRatio;
    expect(actual.top, closeTo(padding.top, 0.5));
    expect(logical.height - actual.bottom, closeTo(padding.bottom, 0.5));
  });

  testWidgets('jobs_advanced_list', (tester) async {
    final model = JobsAdvancedListModel<String>().byEntries(const [
      JobsListEntry(id: 'mail', value: '收件箱'),
    ]);
    addTearDown(model.dispose);
    String? selected;
    await mount(
      tester,
      JobsAdvancedList<String>(
        model: model,
        cellBuilder: (_, item) => ListTile(title: Text(item.value)),
        onOpen: (item) => selected = item.value,
      ),
    );
    expect(find.text('收件箱'), findsOneWidget);
    model.byEntries(const [JobsListEntry(id: 'draft', value: '草稿箱')]);
    await tester.pumpAndSettle();
    expect(find.text('收件箱'), findsNothing);
    await tester.tap(find.text('草稿箱'));
    await tester.pumpAndSettle();
    expect(selected, '草稿箱');
  });

  testWidgets('jobs_contact_index', (tester) async {
    await action(
      tester,
      () async =>
          '${jobsContactAvatarGlyph('  李雷 ')} · ${jobsContactAvatarGlyph(' ')}',
    );
    expect(find.text('李 · #'), findsOneWidget);
  });

  testWidgets('jobs_getx', (tester) async {
    const tag = 'pub-probe';
    var calls = 0;
    await action(tester, () async {
      Get.lazyPutAsync<String>(() async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return '已就绪';
      }, tag: tag);
      final result = await Get.findAsync<String>(tag: tag);
      final repeat = await Get.findAsync<String>(tag: tag);
      await Get.deleteAsync<String>(tag: tag);
      return '${result} · ${repeat}';
    });
    expect(find.text('已就绪 · 已就绪'), findsOneWidget);
    expect(calls, 1);
  });

  testWidgets('jobs_lab_runtime', (tester) async {
    late String encoded;
    await action(tester, () async {
      const text = '离线往返 · 42';
      encoded = JobsLabCodec.compress(text);
      return JobsLabCodec.decompress(encoded);
    });
    expect(encoded, isNot('离线往返 · 42'));
    expect(find.text('离线往返 · 42'), findsOneWidget);
  });

  testWidgets('jobs_safety_get_value', (tester) async {
    await action(tester, () async {
      final data = <String, dynamic>{'count': 8, 'bad': '8'};
      return [
        for (final k in ['count', 'bad', 'none']) safeGet<int>(data, k, -1),
      ].join('/');
    });
    expect(find.text('8/-1/-1'), findsOneWidget);
  });

  testWidgets('jobs_interactive_geometry', (tester) async {
    var progress = 0.0;
    const arc = ArcGeometry();
    await mount(
      tester,
      Center(
        child: SizedBox.square(
          dimension: 220,
          child: StatefulBuilder(
            builder: (_, update) => JobsArcSlider(
              value: progress,
              semanticLabel: '播放进度',
              geometry: arc,
              onChanged: (v) => update(() => progress = v),
            ),
          ),
        ),
      ),
    );
    final center = tester.getCenter(find.byType(JobsArcSlider));
    final drag = await tester.startGesture(arc.pointAt(.25, center, 86));
    await drag.moveTo(arc.pointAt(.5, center, 86));
    await tester.pump();
    await drag.moveTo(arc.pointAt(.75, center, 86));
    await drag.up();
    await tester.pumpAndSettle();
    expect(progress, closeTo(.75, .01));
    expect(find.text('75%'), findsOneWidget);
  });

  testWidgets('jobs_refresh_load', (tester) async {
    final requests = <int>[];
    final controller = JobsRefreshLoadController<String>(
      pageSize: 2,
      fetchPage: (page, size) async {
        requests.add(page);
        return page == 1 ? ['一', '二'] : ['三'];
      },
    );
    addTearDown(controller.dispose);
    await mount(
      tester,
      ListenableBuilder(
        listenable: controller,
        builder: (_, child) => Center(
          child: TextButton(
            onPressed: () => controller.items.isEmpty
                ? controller.refresh(userInitiated: false)
                : controller.loadMore(userInitiated: false),
            child: Text(
              controller.items.isEmpty ? '加载' : controller.items.join(''),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('加载'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(controller.hasMore, isTrue);
    await tester.tap(find.text('一二'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('一二三'), findsOneWidget);
    expect(requests, [1, 2]);
    expect(controller.hasMore, isFalse);
  });

  testWidgets('jobs_profile_interactions', (tester) async {
    final requests = <JobsAuthRequest>[];
    await mount(
      tester,
      SingleChildScrollView(
        child: JobsAuthDoor(
          translate: (key) => key,
          submit: (request) async {
            requests.add(request);
            await Future<void>.delayed(const Duration(milliseconds: 30));
            if (requests.length > 1) return null;
            return (field: JobsAuthField.account, message: '示例校验错误');
          },
        ),
      ),
    );
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, '  sample  ');
    await tester.enterText(fields.last, 'test-value');
    await tester.pumpAndSettle();
    final login = find.widgetWithText(FilledButton, '登录');
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(login);
      await tester.tap(login);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(requests.last.account, 'sample');
      expect(find.text('示例校验错误'), i == 0 ? findsOneWidget : findsNothing);
    }
    expect(requests, hasLength(2));
    expect(tester.widget<TextField>(fields.last).controller!.text, isEmpty);
  });

  testWidgets('jobs_media_source_sheet', (tester) async {
    final choices = <JobsMediaSource?>[];
    await mount(
      tester,
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async =>
                choices.add(await showJobsMediaSourceSheet(context)),
            child: const Text('选取'),
          ),
        ),
      ),
    );
    for (final label in ['相册', '照相', '取消']) {
      await tester.tap(find.text('选取'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('选取'), findsOneWidget);
    }
    expect(choices, [JobsMediaSource.gallery, JobsMediaSource.camera, null]);
  });

  testWidgets('jobs_media_grid', (tester) async {
    final first = JobsGridMedia.asset('sample.png', JobsGridMediaKind.photo);
    final second = JobsGridMedia.asset('sample.png', JobsGridMediaKind.photo);
    var items = [first, second];
    var editing = false;
    late StateSetter update;
    await mount(
      tester,
      Center(
        child: SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (_, setState) {
              update = setState;
              return JobsMediaGrid(
                items: items,
                editing: editing,
                onChanged: (value) => setState(() => items = value),
              );
            },
          ),
        ),
      ),
    );
    final tile = find.byKey(ObjectKey(first));
    await tester.longPress(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('关闭'), findsNothing);
    update(() => editing = true);
    await tester.pumpAndSettle();
    final drag = await tester.startGesture(tester.getCenter(tile));
    await tester.pump(const Duration(milliseconds: 650));
    await drag.moveTo(tester.getCenter(find.byKey(ObjectKey(second))));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(items, [second, first]);
  });
}

Future<void> mount(WidgetTester tester, Widget content) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: content)));
  await tester.pumpAndSettle();
}

Future<void> action(
  WidgetTester tester,
  Future<String> Function() invoke,
) async {
  var message = '运行';
  await mount(
    tester,
    Center(
      child: StatefulBuilder(
        builder: (_, update) => FilledButton(
          onPressed: () async {
            final result = await invoke();
            update(() => message = result);
          },
          child: Text(message),
        ),
      ),
    ),
  );
  await tester.tap(find.text('运行'));
  await tester.pump(const Duration(milliseconds: 120));
  await tester.pumpAndSettle();
}
