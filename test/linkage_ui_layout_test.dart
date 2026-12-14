import 'dart:math' as math;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_strings.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/ui_parity_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@一些常见功能模块页面/Demo@联动分类菜单/联动分类菜单.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@一些常见功能模块页面/Demo@首页联动子页面/SwitchSubPagesDemo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证联动布局页面的尺寸和界面呈现。

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    registerLegacyTranslations();
  });

  test(
    'Second linkage demo keeps search IDs with its catalog subtitle hidden',
    () {
      final entry = uiParityDemos.singleWhere(
        (entry) => entry.id == 'ui-parity-15',
      );
      expect(
        entry.showsCatalogSubtitle,
        isFalse,
      );
      expect(
        entry.tags,
        contains('JobsLinkageMenuViewDemoVC'),
      );
      expect(entry.description, isNotEmpty);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'Linkage fits large text and keeps contrast in ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 660);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.7;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final settings = JobsDemoSettings(
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
        );
        addTearDown(settings.dispose);

        await tester.pumpWidget(
          JobsDemoApp(
            showSettings: false,
            settings: settings,
            home: const MainPage(),
          ),
        );
        await tester.pumpAndSettle();
        final cardTitle = find.textContaining('活动 1').first;
        expect(
          tester.renderObject<RenderParagraph>(cardTitle).didExceedMaxLines,
          isFalse,
        );
        expect(
          tester.takeException(),
          isNull,
        );

        await tester.pumpWidget(
          JobsDemoApp(
            showSettings: false,
            settings: settings,
            home: const LinkedMenuDemo(),
          ),
        );
        await tester.pumpAndSettle();
        final selectedTile = tester.widget<ListTile>(
          find
              .ancestor(
                of: find.text('Flutter 1').first,
                matching: find.byType(ListTile),
              )
              .first,
        );
        final background = selectedTile.selectedTileColor!.computeLuminance();
        final foreground = selectedTile.selectedColor!.computeLuminance();
        expect(
          (math.max(background, foreground) + .05) /
              (math.min(background, foreground) + .05),
          greaterThanOrEqualTo(4.5),
        );
        await tester.tap(find.widgetWithText(ChoiceChip, '内容固定宽'));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
