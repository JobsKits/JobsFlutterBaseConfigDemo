import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/bindings/index.dart';
import 'package:jobs_flutter_base_config/commons/core/app_settings_controller.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/demo_hub_app.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@系统能力与硬件通信/Demo@桌面小组件/桌面小组件.dart';
import 'package:jobs_flutter_base_config/main.dart' show JobsApp;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证 Android 和 iOS 的 GetX 宿主、路由和主题切换。

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> finishRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(
      const Duration(
        milliseconds: 500,
      ),
    );
    await tester.pump();
  }

  testWidgets('切换宿主设置时复用控制器，旧宿主退出不影响新监听', (tester) async {
    final first = JobsDemoSettings();
    final second = JobsDemoSettings();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final oldHost = Object();
    final currentHost = Object();
    AppBindings.bindSettings(first, owner: oldHost);
    final controller = Get.find<AppSettingsController>();

    AppBindings.bindSettings(first, owner: currentHost);
    AppBindings.unbindSettings(oldHost);
    expect(Get.find<AppSettingsController>(), same(controller));
    AppBindings.bindSettings(second, owner: currentHost);
    expect(controller.settings, same(second));
    expect(controller.isClosed, isFalse);

    AppBindings.unbindSettings(currentHost);
    expect(controller.isClosed, isTrue);
    expect(Get.isRegistered<AppSettingsController>(), isFalse);
  });

  testWidgets(
    'iPhone Duo 首页折展与侧边安全区互换时，浮钟让出导航栏，旋转按钮保持在右下角',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      final settings = JobsDemoSettings();
      addTearDown(settings.dispose);
      await settings.init();
      await tester.pumpWidget(
        JobsApp(
          settings: settings,
        ),
      );
      await tester.tap(find.text('跳过'));
      await finishRoute(tester);
      final clock = find.byKey(const ValueKey('floating-clock'));
      final bar = find.byType(cupertino.CupertinoNavigationBar);
      final spin = find.byKey(const ValueKey('floating-spin-position'));
      final home = tester.element(find.byKey(const ValueKey('demo-home')));
      // 首页首帧仍在开屏替换动画中，转场完成后浮层才可点击。
      await finishRoute(tester);
      await tester.tap(spin);
      await tester.pump();
      for (final (size, insets) in [
        (const Size(390, 844), const FakeViewPadding(top: 50, bottom: 34)),
        (const Size(960, 674), const FakeViewPadding(right: 80, bottom: 20)),
        (const Size(960, 674), const FakeViewPadding(left: 80, bottom: 20)),
        (const Size(674, 960), const FakeViewPadding(top: 48, bottom: 20)),
        (const Size(320, 640), const FakeViewPadding(top: 20, bottom: 16)),
      ]) {
        tester.view.physicalSize = size;
        tester.view.padding = insets;
        tester.view.viewPadding = insets;
        await finishRoute(tester);
        final scale = JobsDemoScale.fromSize(size);
        expect(
          tester.getRect(clock).top,
          closeTo(tester.getRect(bar).bottom + scale.height(8), .01),
        );
        expect(
          tester.getRect(clock).left,
          closeTo(insets.left + scale.width(15), .01),
        );
        expect(
          tester.getRect(spin).right,
          closeTo(size.width - insets.right - scale.width(10), .01),
        );
        expect(
          tester.getRect(spin).bottom,
          closeTo(size.height - insets.bottom - scale.height(8), .01),
        );
        expect(
          tester.element(find.byKey(const ValueKey('demo-home'))),
          same(home),
        );
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets(
      '正式入口在 ${platform.name} 使用对应 GetX 宿主并保持路由',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final isIOS = platform == TargetPlatform.iOS;
        final settings = JobsDemoSettings(
          themeMode: ThemeMode.light,
        );
        addTearDown(settings.dispose);
        await settings.init();
        await tester.pumpWidget(
          JobsApp(
            settings: settings,
          ),
        );
        expect(
          Get.find<AppSettingsController>().settings,
          same(settings),
        );
        expect(
          find.byType(isIOS ? GetCupertinoApp : GetMaterialApp),
          findsOneWidget,
        );

        await tester.tap(find.text('跳过'));
        await finishRoute(tester);
        final home = tester.element(find.byKey(const ValueKey('demo-home')));
        final navigator = Navigator.of(home);
        expect(
          Get.key.currentState,
          same(navigator),
        );
        expect(
          find.byType(Navigator),
          findsOneWidget,
        );
        expect(
          ModalRoute.of(home),
          isIOS
              ? isA<cupertino.CupertinoPageRoute<void>>()
              : isA<MaterialPageRoute<void>>(),
        );
        expect(
          find.byType(isIOS ? cupertino.CupertinoNavigationBar : AppBar),
          findsOneWidget,
        );
        final logo = find.byKey(const ValueKey('home-jobs-icon'));
        final drawer = find.byTooltip('打开菜单');
        final menu = find.byKey(const ValueKey('hub-menu'));
        expect(
          tester.getSize(logo).width,
          greaterThan(0),
        );
        expect(
          tester.getCenter(drawer).dx,
          lessThan(tester.getCenter(logo).dx),
        );
        expect(
          tester.getCenter(menu).dx,
          greaterThan(tester.getCenter(logo).dx),
        );

        unawaited(Get.toNamed<void>('/widget'));
        await finishRoute(tester);
        expect(
          find.byType(WidgetDataLabDemo),
          findsOneWidget,
        );

        // 桌面小组件的命名路由也应保留原宿主和当前页面状态。
        final page = tester.state(find.byType(WidgetDataLabDemo));
        expect(settings.uiPlatform, platform);
        await tester.tap(find.byKey(const ValueKey('demo-platform-action')));
        await finishRoute(tester);
        await tester.tap(find.text(isIOS ? 'Android风格' : 'iOS风格'));
        await finishRoute(tester);
        expect(
          Theme.of(tester.element(find.byType(WidgetDataLabDemo))).platform,
          isIOS ? TargetPlatform.android : TargetPlatform.iOS,
        );
        expect(defaultTargetPlatform, platform);
        expect(tester.state(find.byType(WidgetDataLabDemo)), same(page));
        expect(Get.key.currentState, same(navigator));

        Get.find<AppSettingsController>().settings
          ..setThemeMode(ThemeMode.dark)
          ..setLocale(const Locale('en'));
        await finishRoute(tester);
        final detail = tester.element(find.byType(WidgetDataLabDemo));
        expect(
          Theme.of(detail).brightness,
          Brightness.dark,
        );
        expect(
          Localizations.localeOf(detail),
          const Locale('en'),
        );
        expect(
          Navigator.of(detail),
          same(navigator),
        );
        expect(Get.currentRoute, '/widget');

        Get.back<void>();
        await finishRoute(tester);
        expect(
          find.byKey(const ValueKey('demo-home')),
          findsOneWidget,
        );
        await tester.tap(menu);
        await finishRoute(tester);
        await tester.tap(find.text('Search demos'));
        await finishRoute(tester);
        final search = find.byKey(const ValueKey('hub-search'));
        expect(
          tester.widget(search),
          isIOS ? isA<cupertino.CupertinoTextField>() : isA<TextField>(),
        );
        await tester.enterText(search, 'BasicMessageChannel');
        await finishRoute(tester);
        expect(
          find.widgetWithText(ListTile, 'BasicMessageChannel'),
          findsOneWidget,
        );

        expect(
          tester.takeException(),
          isNull,
        );
        await tester.pumpWidget(const SizedBox());
        expect(
          Get.isRegistered<AppSettingsController>(),
          isFalse,
        );
      },
    );
  }

  for (final host in JobsAppHost.values) {
    testWidgets(
      '${host.name} settings cycle appearance on the same page',
      (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final locale = host == JobsAppHost.material
            ? const Locale('zh')
            : const Locale('en');
        final strings = JobsDemoStrings(locale);
        final settings = JobsDemoSettings(
          locale: locale,
        );
        addTearDown(settings.dispose);
        await settings.init();
        await tester.pumpWidget(
          JobsApp(
            settings: settings,
            host: host,
          ),
        );
        await tester.pump(
          const Duration(
            seconds: 2,
          ),
        );
        await finishRoute(tester);

        await tester.tap(find.byKey(const ValueKey('hub-menu')));
        await finishRoute(tester);
        await tester.tap(find.text(strings.text('设置')).hitTestable());
        await finishRoute(tester);

        final routeList = find.byKey(const ValueKey('hub-settings-list'));
        final theme = find.descendant(
          of: routeList,
          matching: find.widgetWithText(
            ListTile,
            strings.text('主题'),
          ),
        );
        final appBar = find.widgetWithText(
          AppBar,
          strings.text('设置'),
        );
        final backButton = find.descendant(
          of: appBar,
          matching: find.byType(BackButton),
        );
        expect(
          tester.widget<AppBar>(appBar).actions ?? <Widget>[],
          isEmpty,
        );
        expect(backButton, findsOneWidget);
        expect(
          find.descendant(
            of: theme,
            matching: find.text(strings.text('跟随系统')),
          ),
          findsOneWidget,
        );

        final preferences = await SharedPreferences.getInstance();
        for (final (mode, title, brightness) in [
          (ThemeMode.light, '白天', Brightness.light),
          (ThemeMode.dark, '黑夜', Brightness.dark),
          (ThemeMode.system, '跟随系统', Brightness.dark),
        ]) {
          await tester.tap(theme);
          await finishRoute(tester);
          expect(settings.themeMode, mode);
          expect(
            preferences.getInt('jobs_demo_theme'),
            mode.index,
          );
          expect(
            ModalRoute.of(tester.element(routeList))?.isCurrent,
            isTrue,
          );
          expect(
            Theme.of(tester.element(theme)).brightness,
            brightness,
          );
          expect(
            find.descendant(
              of: theme,
              matching: find.text(strings.text(title)),
            ),
            findsOneWidget,
          );
        }
        tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.light;
        await finishRoute(tester);
        expect(
          Theme.of(tester.element(theme)).brightness,
          Brightness.light,
        );

        await tester.tap(backButton);
        await finishRoute(tester);
        expect(
          find.byKey(const ValueKey('hub-menu')),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      '${host.name} uses its app shell and keeps shared services',
      (
        tester,
      ) async {
        final settings = JobsDemoSettings(
          themeMode: ThemeMode.light,
        );
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          JobsApp(
            settings: settings,
            host: host,
          ),
        );
        expect(
          find.byKey(const ValueKey('splash')),
          findsOneWidget,
        );
        expect(
          find.byType(switch (host) {
            JobsAppHost.material => MaterialApp,
            JobsAppHost.cupertino => cupertino.CupertinoApp,
            JobsAppHost.get => GetMaterialApp,
          }),
          findsOneWidget,
        );
        if (host != JobsAppHost.get) {
          expect(
            find.byType(GetMaterialApp),
            findsNothing,
          );
        }
        if (host == JobsAppHost.cupertino) {
          expect(
            find.byType(MaterialApp),
            findsNothing,
          );
        }

        await tester.pump(
          const Duration(
            seconds: 2,
          ),
        );
        await finishRoute(tester);
        final home = tester.element(find.byKey(const ValueKey('demo-home')));
        if (host == JobsAppHost.cupertino) {
          expect(
            ModalRoute.of(home),
            isA<cupertino.CupertinoPageRoute<void>>(),
          );
        }
        final navigator = Get.key.currentState;
        expect(
          navigator,
          same(Navigator.of(home)),
        );

        settings.setThemeMode(ThemeMode.dark);
        settings.setLocale(const Locale('fr'));
        await finishRoute(tester);
        expect(
          Theme.of(home).brightness,
          Brightness.dark,
        );
        expect(
          Localizations.localeOf(home),
          const Locale('fr'),
        );
        expect(
          Get.locale,
          const Locale('fr'),
        );
        expect(
          Get.key.currentState,
          same(navigator),
        );

        unawaited(Get.toNamed<void>('/widget'));
        await finishRoute(tester);
        expect(
          find.byType(WidgetDataLabDemo),
          findsOneWidget,
        );
        expect(Get.currentRoute, '/widget');
        Get.back<void>();
        await finishRoute(tester);

        final focus = FocusNode();
        addTearDown(focus.dispose);
        unawaited(
          navigator!.push(
            host.page(
              (_) => Scaffold(
                body: Column(
                  children: [
                    TextField(
                      focusNode: focus,
                    ),
                    const Expanded(
                      child: SizedBox.expand(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await finishRoute(tester);
        await tester.tap(find.byType(TextField));
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        await tester.tapAt(const Offset(400, 350));
        await tester.pump();
        expect(focus.hasFocus, isFalse);
        expect(
          tester.takeException(),
          isNull,
        );
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
