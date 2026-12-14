import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart';
import 'package:material_ui/material_ui.dart';

// 作用：验证系统状态栏样式预设、预览和跟随应用主题。

void main() {
  setUp(registerSystemUiOverlayStyleTranslations);

  const lightPreset = ValueKey('system-overlay-preset-light');
  const darkPreset = ValueKey('system-overlay-preset-dark');
  const defaultPreset = ValueKey('system-overlay-preset-appDefault');
  const statusContrast = ValueKey('system-overlay-status-contrast');
  const navigationContrast = ValueKey('system-overlay-navigation-contrast');

  Future<void> select(WidgetTester tester, ValueKey<String> preset) async {
    await tester.tap(find.byKey(preset));
    await tester.pumpAndSettle();
  }

  JobsDemoAppBar appBar(WidgetTester tester) =>
      tester.widget<JobsDemoAppBar>(find.byType(JobsDemoAppBar));

  testWidgets(
    'presets update the preview and default follows app theme',
    (
      tester,
    ) async {
      final settings = JobsDemoSettings(
        themeMode: ThemeMode.light,
      );
      addTearDown(settings.dispose);
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        JobsDemoApp(
          settings: settings,
          showSettings: false,
          home: const SystemUiOverlayStyleDemo(),
        ),
      );

      expect(
        appBar(tester).systemOverlayStyle,
        jobsDemoSystemOverlayStyle(Brightness.light),
      );
      expect(
        find.byKey(statusContrast),
        findsNothing,
      );
      expect(
        find.byKey(navigationContrast),
        findsNothing,
      );

      await select(tester, darkPreset);
      final dark = jobsDemoSystemOverlayStyle(Brightness.dark);
      expect(
        appBar(tester).systemOverlayStyle,
        dark.copyWith(
          systemNavigationBarContrastEnforced: false,
        ),
      );
      expect(
        tester
            .widget<ColoredBox>(
              find.byKey(const ValueKey('system-overlay-preview-status')),
            )
            .color,
        dark.statusBarColor,
      );
      expect(
        tester
            .widget<ColoredBox>(
              find.byKey(const ValueKey('system-overlay-preview-navigation')),
            )
            .color,
        dark.systemNavigationBarColor,
      );

      settings.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      await select(tester, lightPreset);
      expect(
        appBar(tester).systemOverlayStyle?.statusBarColor,
        Colors.white,
      );
      expect(
        appBar(tester).systemOverlayStyle?.statusBarIconBrightness,
        Brightness.dark,
      );
      expect(
        appBar(tester).systemOverlayStyle?.statusBarBrightness,
        Brightness.light,
      );
      expect(
        appBar(tester).systemOverlayStyle?.systemStatusBarContrastEnforced,
        isFalse,
      );
      expect(
        appBar(tester).systemOverlayStyle?.systemNavigationBarColor,
        Colors.white,
      );
      expect(
        appBar(tester).systemOverlayStyle?.systemNavigationBarIconBrightness,
        Brightness.dark,
      );
      expect(
        appBar(tester).systemOverlayStyle?.systemNavigationBarDividerColor,
        Colors.white,
      );
      expect(
        appBar(tester).systemOverlayStyle?.systemNavigationBarContrastEnforced,
        isFalse,
      );

      await select(tester, defaultPreset);
      expect(
        appBar(tester).systemOverlayStyle,
        dark,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    'Android merges top and bottom regions and restores host on pop',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.padding = const FakeViewPadding(
        top: 42,
        bottom: 34,
      );
      tester.view.viewPadding = const FakeViewPadding(
        top: 42,
        bottom: 34,
      );
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      final settings = JobsDemoSettings(
        themeMode: ThemeMode.light,
      );
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        JobsDemoApp(
          settings: settings,
          showSettings: false,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const SystemUiOverlayStyleDemo(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await select(tester, darkPreset);
      expect(
        SystemChrome.latestStyle,
        jobsDemoSystemOverlayStyle(Brightness.dark).copyWith(
          systemNavigationBarContrastEnforced: false,
        ),
      );

      await select(tester, statusContrast);
      expect(
        SystemChrome.latestStyle?.systemStatusBarContrastEnforced,
        isTrue,
      );
      expect(
        SystemChrome.latestStyle?.systemNavigationBarContrastEnforced,
        isFalse,
      );
      await select(tester, navigationContrast);
      expect(
        SystemChrome.latestStyle?.systemStatusBarContrastEnforced,
        isTrue,
      );
      expect(
        SystemChrome.latestStyle?.systemNavigationBarContrastEnforced,
        isTrue,
      );
      await select(tester, navigationContrast);

      final context = tester.element(find.byType(SystemUiOverlayStyleDemo));
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      expect(
        SystemChrome.latestStyle,
        jobsDemoSystemOverlayStyle(Brightness.light),
      );
    },
  );
}
