import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demo_hub/demo_hub_app.dart';
import 'package:jobs_flutter_base_config/demos/Demo@桌面小组件/桌面小组件.dart';
import 'package:jobs_flutter_base_config/main.dart' show JobsApp;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> finishRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  for (final host in JobsAppHost.values) {
    testWidgets('${host.name} settings cycle appearance on the same page', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final locale = host == JobsAppHost.material
          ? const Locale('zh')
          : const Locale('en');
      final strings = JobsDemoStrings(locale);
      final settings = JobsDemoSettings(locale: locale);
      addTearDown(settings.dispose);
      await settings.init();
      await tester.pumpWidget(JobsApp(settings: settings, host: host));
      await tester.pump(const Duration(seconds: 2));
      await finishRoute(tester);

      await tester.tap(find.byKey(const ValueKey('hub-menu')));
      await finishRoute(tester);
      await tester.tap(find.text(strings.text('设置')).hitTestable());
      await finishRoute(tester);

      final routeList = find.byKey(const ValueKey('hub-settings-list'));
      final theme = find.descendant(
        of: routeList,
        matching: find.widgetWithText(ListTile, strings.text('主题')),
      );
      final appBar = find.widgetWithText(AppBar, strings.text('设置'));
      final backButton = find.descendant(
        of: appBar,
        matching: find.byType(BackButton),
      );
      expect(tester.widget<AppBar>(appBar).actions ?? <Widget>[], isEmpty);
      expect(backButton, findsOneWidget);
      expect(
        find.descendant(of: theme, matching: find.text(strings.text('跟随系统'))),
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
        expect(preferences.getInt('jobs_demo_theme'), mode.index);
        expect(ModalRoute.of(tester.element(routeList))?.isCurrent, isTrue);
        expect(Theme.of(tester.element(theme)).brightness, brightness);
        expect(
          find.descendant(of: theme, matching: find.text(strings.text(title))),
          findsOneWidget,
        );
      }
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await finishRoute(tester);
      expect(Theme.of(tester.element(theme)).brightness, Brightness.light);

      await tester.tap(backButton);
      await finishRoute(tester);
      expect(find.byKey(const ValueKey('hub-menu')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('${host.name} uses its app shell and keeps shared services', (
      tester,
    ) async {
      final settings = JobsDemoSettings(themeMode: ThemeMode.light);
      addTearDown(settings.dispose);
      await tester.pumpWidget(JobsApp(settings: settings, host: host));
      expect(find.byKey(const ValueKey('splash')), findsOneWidget);
      expect(
        find.byType(switch (host) {
          JobsAppHost.material => MaterialApp,
          JobsAppHost.cupertino => cupertino.CupertinoApp,
          JobsAppHost.get => GetMaterialApp,
        }),
        findsOneWidget,
      );
      if (host != JobsAppHost.get) {
        expect(find.byType(GetMaterialApp), findsNothing);
      }
      if (host == JobsAppHost.cupertino) {
        expect(find.byType(MaterialApp), findsNothing);
      }

      await tester.pump(const Duration(seconds: 2));
      await finishRoute(tester);
      final home = tester.element(find.byKey(const ValueKey('demo-home')));
      if (host == JobsAppHost.cupertino) {
        expect(ModalRoute.of(home), isA<cupertino.CupertinoPageRoute<void>>());
      }
      final navigator = Get.key.currentState;
      expect(navigator, same(Navigator.of(home)));

      settings.setThemeMode(ThemeMode.dark);
      settings.setLocale(const Locale('fr'));
      await finishRoute(tester);
      expect(Theme.of(home).brightness, Brightness.dark);
      expect(Localizations.localeOf(home), const Locale('fr'));
      expect(Get.locale, const Locale('fr'));
      expect(Get.key.currentState, same(navigator));

      unawaited(Get.toNamed<void>('/widget'));
      await finishRoute(tester);
      expect(find.byType(WidgetDataLabDemo), findsOneWidget);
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
                  TextField(focusNode: focus),
                  const Expanded(child: SizedBox.expand()),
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
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
