import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
// Verify the actual SDK root below the preview.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' as sdk_cupertino;
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk_material;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/extra_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart'
    as independent;
import 'package:material_ui/material_ui.dart' as material;
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证自适应 Demo 能独立启动，页面和弹窗随平台切换。

void main() {
  testWidgets(
    'standalone main adapts its app root and opens the dialog',
    (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      addTearDown(Get.reset);
      await independent.main();
      await tester.pumpAndSettle();

      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      expect(
        find.byType(Navigator),
        findsOneWidget,
      );
      expect(
        find.byType(
          ios ? sdk_cupertino.CupertinoApp : sdk_material.MaterialApp,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('显示弹窗'));
      await tester.pumpAndSettle();
      expect(
        find.byType(
          ios ? cupertino.CupertinoAlertDialog : material.AlertDialog,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('确认'));
      await tester.pumpAndSettle();
      expect(
        find.text('显示弹窗'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _mobile,
  );

  testWidgets(
    'directory demo preserves switch and editor state when changing source UI',
    (tester) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final entry = extraDemos.singleWhere(
        (entry) => entry.id == 'adaptive-ui',
      );
      final settings = JobsDemoSettings(
        themeMode: material.ThemeMode.light,
      );
      final editor = find.byType(
        ios ? cupertino.CupertinoTextField : material.TextField,
      );
      final control = find.byType(
        ios ? cupertino.CupertinoSwitch : material.Switch,
      );
      addTearDown(settings.dispose);

      await tester.pumpWidget(
        JobsDemoScope(
          settings: settings,
          child: material.MaterialApp(
            locale: const Locale('en'),
            supportedLocales: jobsDemoLocales,
            localizationsDelegates: jobsDemoLocalizationDelegates,
            home: Builder(
              builder: entry.buildPage,
            ),
          ).ui,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Platform-adaptive UI'),
        findsOneWidget,
      );
      await tester.enterText(editor, 'Same draft');
      await tester.tap(control);
      await tester.pumpAndSettle();

      final context = tester.element(editor);
      final dateLabel = material.MaterialLocalizations.of(context)
          .formatCompactDate(DateTime.now());
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      expect(
        find.byType(
          ios ? cupertino.CupertinoDatePicker : material.DatePickerDialog,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        find.text(dateLabel),
        findsOneWidget,
      );

      await tester.tap(find.text('Cupertino'));
      await tester.pumpAndSettle();

      expect(
        find.text('Same draft'),
        findsOneWidget,
      );
      expect(
        find.text(dateLabel),
        findsOneWidget,
      );
      final switchWidget = tester.widget(control);
      final value = switchWidget is cupertino.CupertinoSwitch
          ? switchWidget.value
          : (switchWidget as material.Switch).value;
      expect(value, isTrue);

      await tester.tap(find.text('Show dialog'));
      await tester.pumpAndSettle();
      expect(
        find.byType(
          ios ? cupertino.CupertinoAlertDialog : material.AlertDialog,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        find.text('Same draft'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _mobile,
  );
}

const _mobile = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});
