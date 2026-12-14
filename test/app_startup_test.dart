import 'dart:async';
import 'package:dart_ping/dart_ping.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/core/app_initializer.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@启动与路由演示/startup_routing_demo.dart';
import 'package:jobs_flutter_base_config/main.dart' as application;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

// 作用：验证应用启动时读写当前设置并迁移旧版偏好。

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const sqlite = MethodChannel('com.tekartik.sqflite');
  setUp(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      sqlite,
      (_) async {
        throw PlatformException(
          code: 'no_native_sqlite_in_widget_tests',
        );
      },
    );
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(sqlite, null);
  });

  test(
    'valid legacy settings migrate to the one app settings store',
    () async {
      SharedPreferences.setMockInitialValues({
        'theme_mode': ThemeMode.dark.index,
        'app_language': 'zh_TW',
        'currentLanguageType': 'en',
      });
      final settings = await AppInitializer.init();
      final prefs = await SharedPreferences.getInstance();
      expect(
        settings.themeMode,
        ThemeMode.dark,
      );
      expect(
        settings.locale.toLanguageTag(),
        'zh-Hant',
      );
      expect(
        prefs.getInt('jobs_demo_theme'),
        ThemeMode.dark.index,
      );
      expect(
        prefs.getString('jobs_demo_locale'),
        'zh-Hant',
      );
      expect(
        prefs.getString('app_language'),
        'zh_TW',
      );
      settings.dispose();
    },
  );

  test(
    'valid current settings win over old values',
    () async {
      SharedPreferences.setMockInitialValues({
        'jobs_demo_theme': ThemeMode.system.index,
        'jobs_demo_locale': 'ko',
        'theme_mode': ThemeMode.dark.index,
        'app_language': 'en',
      });
      final settings = await AppInitializer.init();
      expect(
        settings.themeMode,
        ThemeMode.system,
      );
      expect(
        settings.locale.languageCode,
        'ko',
      );
      settings.dispose();
    },
  );

  test(
    'invalid preferences fall back without invalid enum or type reads',
    () async {
      SharedPreferences.setMockInitialValues({
        'jobs_demo_theme': 'invalid',
        'jobs_demo_locale': 'unsupported',
        'theme_mode': 99,
        'app_language': 1,
        'currentLanguageType': 'en_US',
      });
      final settings = await AppInitializer.init();
      expect(
        settings.themeMode,
        ThemeMode.system,
      );
      expect(
        settings.locale.languageCode,
        'en',
      );
      settings.dispose();
    },
  );

  testWidgets(
    'production main loads time zones and opens the splash then hub',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'theme_mode': ThemeMode.dark.index,
        'app_language': 'fr',
      });
      await tester.pumpWidget(const SizedBox.shrink());
      application.main();
      await tester.pump();
      expect(
        tz.getLocation('Asia/Shanghai').name,
        'Asia/Shanghai',
      );
      expect(
        DateFormat.MMMM('fr').format(DateTime(2026, 1)),
        'janvier',
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('splash')),
        findsOneWidget,
      );
      await tester.pump(
        const Duration(
          seconds: 2,
        ),
      );
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 500,
        ),
      );
      await tester.pump();
      final hub = find.byKey(const ValueKey('demo-home'));
      expect(hub, findsOneWidget);
      expect(
        find.byKey(const ValueKey('splash')),
        findsNothing,
      );
      expect(
        Theme.of(tester.element(hub)).brightness,
        Brightness.dark,
      );
      expect(
        Localizations.localeOf(tester.element(hub)).languageCode,
        'fr',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'production main requests host orientation and all system-bar values',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'jobs_demo_theme': ThemeMode.light.index,
      });
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final styles = <Map<Object?, Object?>>[];
      final orientations = <Object?>[];
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemChrome.setSystemUIOverlayStyle') {
            styles.add(call.arguments as Map<Object?, Object?>);
          }
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            orientations.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      application.main();
      await tester.pump();
      expect(
        orientations,
        [isEmpty],
      );
      await tester.pump();
      const expected = {
        'statusBarColor': 0xFFFFFFFF,
        'statusBarIconBrightness': 'Brightness.dark',
        'statusBarBrightness': 'Brightness.light',
        'systemStatusBarContrastEnforced': false,
        'systemNavigationBarColor': 0xFFFFFFFF,
        'systemNavigationBarIconBrightness': 'Brightness.dark',
        'systemNavigationBarDividerColor': 0xFFFFFFFF,
        'systemNavigationBarContrastEnforced': true,
      };
      expect(
        styles,
        contains(
          allOf([
            for (final entry in expected.entries)
              containsPair(entry.key, entry.value),
          ]),
        ),
      );
      await tester.pump(
        const Duration(
          seconds: 2,
        ),
      );
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 500,
        ),
      );
      await tester.pump();
      final hub = find.byKey(const ValueKey('demo-home'));
      final homeBar = find.descendant(
        of: hub,
        matching: find.byType(AppBar),
      );
      expect(
        tester.widget<AppBar>(homeBar).systemOverlayStyle,
        jobsDemoSystemOverlayStyle(Brightness.light),
      );
      final settings = JobsDemoScope.of(tester.element(hub));
      settings.setThemeMode(ThemeMode.dark);
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 400,
        ),
      );
      expect(
        tester.widget<AppBar>(homeBar).systemOverlayStyle,
        jobsDemoSystemOverlayStyle(Brightness.dark),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'iOS startup prepares SQLite, registers Ping and resets badges',
    (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final previousPingFactory = Ping.iosFactory;
      Ping.iosFactory = null;
      addTearDown(() => Ping.iosFactory = previousPingFactory);

      SharedPreferences.setMockInitialValues({});
      final messenger = tester.binding.defaultBinaryMessenger;
      const engagelab = MethodChannel('flutter_plugin_engagelab');
      final badgeCalls = <MethodCall>[];
      messenger.setMockMethodCallHandler(
        engagelab,
        (call) async {
          badgeCalls.add(call);
          return {
            'code': 0,
          };
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(engagelab, null));
      final databaseCalls = <MethodCall>[];
      messenger.setMockMethodCallHandler(
        sqlite,
        (call) async {
          databaseCalls.add(call);
          return switch (call.method) {
            'getDatabasesPath' => '/tmp/jobs-flutter-databases',
            'openDatabase' => {
              'id': 1,
            },
            'query' => {
              'columns': ['user_version'],
              'rows': [
                [0],
              ],
            },
            _ => null,
          };
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(sqlite, null));

      await tester.pumpWidget(const SizedBox.shrink());
      application.main();
      await tester.pump();
      expect(Ping.iosFactory, isNotNull);
      expect(
        databaseCalls.map((call) => call.method),
        containsAllInOrder([
          'getDatabasesPath',
          'openDatabase',
          'execute',
          'closeDatabase',
        ]),
      );
      final open = databaseCalls.firstWhere(
        (call) => call.method == 'openDatabase',
      );
      expect(
        open.arguments['path'],
        endsWith('/demo.db'),
      );
      expect(
        databaseCalls
            .where((call) => call.method == 'execute')
            .map((call) => call.arguments['sql']),
        contains(startsWith('CREATE TABLE items')),
      );

      await tester.pump();
      expect(
        badgeCalls,
        hasLength(1),
      );
      final lifecycle = tester.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.resumed);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        badgeCalls,
        hasLength(1),
      );
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        lifecycle(state);
      }
      await tester.pump();
      expect(
        badgeCalls.map((call) => call.method),
        ['setBadge', 'setBadge'],
      );
      expect(
        badgeCalls.map((call) => call.arguments),
        [
          [0],
          [0],
        ],
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'global loading shares the app overlay and scales with the window',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'jobs_demo_theme': ThemeMode.light.index,
        'jobs_demo_locale': 'zh',
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(600, 350);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<void> finishTransition() async {
        await tester.pump();
        await tester.pump(
          const Duration(
            milliseconds: 450,
          ),
        );
        await tester.pump();
      }

      await tester.pumpWidget(const SizedBox.shrink());
      application.main();
      await tester.pump();
      await tester.pump();
      await tester.pump(
        const Duration(
          seconds: 2,
        ),
      );
      await finishTransition();

      final home = tester.element(find.byKey(const ValueKey('demo-home')));
      final loading = EasyLoading.instance;
      final smallFont = loading.fontSize;
      final lightColor = loading.backgroundColor;
      final globalOverlay = loading.overlayEntry;
      expect(globalOverlay, isNotNull);
      unawaited(EasyLoading.showToast('Global loading feedback'));
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 250,
        ),
      );
      expect(
        find.text('Global loading feedback'),
        findsOneWidget,
      );
      await EasyLoading.dismiss(
        animation: false,
      );
      await finishTransition();

      tester.view.physicalSize = const Size(900, 540);
      JobsDemoScope.of(home).setThemeMode(ThemeMode.dark);
      await finishTransition();
      expect(
        loading.fontSize,
        greaterThan(smallFont),
      );
      expect(
        loading.backgroundColor,
        isNot(lightColor),
      );

      final navigation = Navigator.of(home);
      unawaited(
        navigation.push<void>(
          MaterialPageRoute(
            builder: (_) => const LoadingFeedbackDemo(),
          ),
        ),
      );
      await finishTransition();
      expect(
        find.byType(FlutterEasyLoading),
        findsOneWidget,
      );
      expect(
        loading.overlayEntry,
        same(globalOverlay),
      );

      await tester.tap(find.text('显示进度'));
      await finishTransition();
      expect(
        find.text('65%'),
        findsOneWidget,
      );
      navigation.pop();
      await finishTransition();
      expect(EasyLoading.isShow, isFalse);
      expect(
        loading.overlayEntry,
        same(globalOverlay),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'sample splash replaces once and back cancels outstanding navigation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        const JobsDemoApp(
          showSettings: false,
          home: StartupRoutingDemo(),
        ),
      );
      await tester.pump();
      final open = find.widgetWithText(FilledButton, '开屏演示');
      final splash = find.byKey(const ValueKey('startup-demo-splash'));
      final destination = find.byKey(
        const ValueKey('startup-demo-destination'),
      );

      await tester.tap(open);
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 400,
        ),
      );
      expect(splash, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.pump(
        const Duration(
          seconds: 2,
        ),
      );
      expect(open, findsOneWidget);
      expect(destination, findsNothing);

      await tester.tap(open);
      await tester.pump();
      await tester.pump(
        const Duration(
          seconds: 1,
        ),
      );
      await tester.pumpAndSettle();
      expect(splash, findsNothing);
      expect(destination, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(open, findsOneWidget);

      await tester.tap(open);
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 400,
        ),
      );
      await tester.tap(find.widgetWithText(TextButton, '跳过'));
      await tester.pumpAndSettle();
      await tester.pump(
        const Duration(
          seconds: 2,
        ),
      );
      expect(destination, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(open, findsOneWidget);
    },
  );
}
