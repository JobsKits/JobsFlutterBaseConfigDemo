import 'dart:convert';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/pages/demo_hub/hub_catalog.dart';

// 作用：根据基线核对 Demo 菜单的动作、图标和交互覆盖。

// 遍历真实目录构建入口，检查公共说明和主题操作。
void main() {
  final entries = hubDemos;

  testWidgets(
    'all registered Demo routes expose one working help and direct global theme',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final registeredIds = entries.map((e) => e.id).toSet();
      final snapshot = jsonDecode(
        File('test/fixtures/demo_toolbar_baseline_2026_11_16.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      final baselineIds = (snapshot['ids'] as List).cast<String>().toSet();
      expect(
        baselineIds,
        hasLength(299),
        reason: 'Previously verified baseline snapshot',
      );
      expect(
        registeredIds,
        hasLength(entries.length),
        reason: 'Every registration must have a unique stable ID',
      );
      expect(
        registeredIds,
        containsAll(baselineIds),
        reason: 'Adding a Demo must preserve all previously verified IDs',
      );
      final checkedIds = <String>{};
      for (final entry in entries) {
        final settings = JobsDemoSettings(
          themeMode: ThemeMode.light,
        );
        await tester.pumpWidget(
          JobsDemoScope(
            settings: settings,
            child: AnimatedBuilder(
              animation: settings,
              builder: (_, __) => GetMaterialApp(
                theme: jobsLegacyTheme(jobsDemoTheme(Brightness.light)),
                builder: jobsModernGetBuilder,
                darkTheme: jobsLegacyTheme(jobsDemoTheme(Brightness.dark)),
                themeMode: jobsLegacyThemeMode(settings.themeMode),
                locale: settings.locale,
                supportedLocales: jobsDemoLocales,
                localizationsDelegates: jobsDemoLocalizationDelegates,
                home: Builder(
                  builder: entry.buildPage,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(
          const Duration(
            milliseconds: 200,
          ),
        );
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: entry.id,
        );
        final direct = find.byKey(const ValueKey('demo-theme-action'));
        final help = find.byKey(const ValueKey('demo-description-action'));
        expect(
          direct,
          findsOneWidget,
          reason: entry.id,
        );
        expect(
          help,
          findsOneWidget,
          reason: entry.id,
        );
        expect(
          tester.getCenter(direct).dx,
          greaterThan(tester.getCenter(help).dx),
          reason: entry.id,
        );
        expect(
          entry.description,
          isNotEmpty,
          reason: entry.id,
        );
        await tester.tap(help);
        await tester.pump();
        await tester.pump(
          const Duration(
            milliseconds: 400,
          ),
        );
        final descriptionPage = find.byKey(
          const ValueKey('demo-description-page'),
        );
        expect(
          descriptionPage,
          findsOneWidget,
          reason: entry.id,
        );
        expect(
          find.text(entry.description!),
          findsOneWidget,
          reason: entry.id,
        );
        await tester.tap(
          find.descendant(
            of: descriptionPage,
            matching: find.byType(BackButton),
          ),
        );
        await tester.pump();
        await tester.pump(
          const Duration(
            milliseconds: 400,
          ),
        );
        await tester.pump();
        await tester.tap(direct);
        await tester.pump();
        await tester.pump(
          const Duration(
            milliseconds: 350,
          ),
        );
        await tester.pump();
        expect(
          settings.themeMode,
          ThemeMode.dark,
          reason: entry.id,
        );
        for (final toolbar in find.byType(JobsDemoAppBar).evaluate()) {
          expect(
            Theme.of(toolbar).brightness,
            Brightness.dark,
            reason: '${entry.id}: actual Material toolbar theme',
          );
        }
        for (final page in find.byType(CupertinoPageScaffold).evaluate()) {
          expect(
            CupertinoTheme.of(page).brightness,
            Brightness.dark,
            reason: '${entry.id}: actual Cupertino page theme',
          );
        }
        expect(
          tester.takeException(),
          isNull,
          reason: entry.id,
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(
          const Duration(
            seconds: 1,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: entry.id,
        );
        settings.dispose();
        checkedIds.add(entry.id);
      }
      expect(
        checkedIds,
        unorderedEquals(registeredIds),
        reason: 'The actual theme interaction must run for the complete current registry',
      );
      debugPrint(
        'Demo toolbar coverage: ${checkedIds.length} registered; ${baselineIds.length} baseline IDs preserved',
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
}
