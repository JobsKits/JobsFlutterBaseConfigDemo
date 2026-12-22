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
import 'package:jobs_flutter_base_config/pages/demo_hub/native_widget_teaching_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart'
    as independent;
import 'package:material_ui/material_ui.dart' as material;
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证自适应 Demo 能独立启动，页面和弹窗随平台切换。

void main() {
  testWidgets('switch keeps its value when the preview style changes', (
    tester,
  ) async {
    final entry = nativeWidgetTeachingDemos.singleWhere(
      (entry) => entry.id == 'native-widget-switch',
    );
    final settings = JobsDemoSettings()..setUiPlatform(TargetPlatform.android);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      JobsDemoApp(
        settings: settings,
        showSettings: false,
        home: Builder(builder: entry.builder),
      ),
    );
    final control = find.byKey(const ValueKey('switch-example'));
    await tester.tap(control);
    await tester.pumpAndSettle();
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      settings.setUiPlatform(platform);
      await tester.pumpAndSettle();
      expect(material.Theme.of(tester.element(control)).platform, platform);
      expect(tester.widget<material.Switch>(control).value, isTrue);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  final nativeControls = {
    'checkbox': cupertino.CupertinoCheckbox,
    'radio': cupertino.CupertinoRadio<String>,
    'slider': cupertino.CupertinoSlider,
    'circular-progress-indicator': cupertino.CupertinoActivityIndicator,
  };
  for (final control in nativeControls.entries) {
    testWidgets(
      '${control.key} adopts the preview style and switches back',
      (tester) async {
        final entry = nativeWidgetTeachingDemos.singleWhere(
          (entry) => entry.id == 'native-widget-${control.key}',
        );
        final settings = JobsDemoSettings()
          ..setUiPlatform(TargetPlatform.android);
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          JobsDemoApp(
            settings: settings,
            showSettings: false,
            home: Builder(builder: entry.builder),
          ),
        );
        final cupertinoControl = find.byType(control.value);
        expect(cupertinoControl, findsNothing);
        // 进度圈会一直转，按帧检查切换结果，避免等待动画结束。
        settings.setUiPlatform(TargetPlatform.iOS);
        await tester.pump();
        expect(cupertinoControl, findsWidgets);
        settings.setUiPlatform(TargetPlatform.android);
        await tester.pump();
        expect(cupertinoControl, findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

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
    'switches preview controls, dialogs and pickers without replacing the app',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      addTearDown(Get.reset);
      await independent.main();
      await tester.pumpAndSettle();

      final device = defaultTargetPlatform;
      final ios = device == TargetPlatform.iOS;
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      final style = find.byKey(const ValueKey('demo-platform-action'));
      await tester.enterText(find.byType(EditableText), '跨端草稿');
      await tester.tap(
        find.byType(ios ? cupertino.CupertinoSwitch : material.Switch),
      );
      await tester.pumpAndSettle();

      // 实际点按公共入口，分别验证当前设备和另一套风格，不替换模拟器平台。
      for (final previewIOS in [!ios, ios]) {
        await tester.tap(style);
        await tester.pumpAndSettle();
        await tester.tap(find.text(previewIOS ? 'iOS风格' : 'Android风格'));
        await tester.pumpAndSettle();
        expect(defaultTargetPlatform, device);
        expect(useCupertinoUi, ios);
        expect(useMaterialUi, !ios);
        expect(
          tester.state<NavigatorState>(find.byType(Navigator)),
          same(navigator),
        );
        expect(style, findsOneWidget);
        expect(
          find.byType(
            previewIOS ? cupertino.CupertinoNavigationBar : JobsDemoAppBar,
          ),
          findsOneWidget,
        );
        expect(
          find.byType(
            previewIOS ? cupertino.CupertinoTextField : material.TextField,
          ),
          findsOneWidget,
        );
        expect(find.text('跨端草稿'), findsOneWidget);
        final control = tester.widget(
          find.byType(previewIOS ? cupertino.CupertinoSwitch : material.Switch),
        );
        expect(
          control is cupertino.CupertinoSwitch
              ? control.value
              : (control as material.Switch).value,
          isTrue,
        );

        await tester.tap(find.text('显示弹窗'));
        await tester.pumpAndSettle();
        expect(
          find.byType(
            previewIOS ? cupertino.CupertinoAlertDialog : material.AlertDialog,
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('确认'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('选择日期'));
        await tester.pumpAndSettle();
        expect(
          find.byType(
            previewIOS
                ? cupertino.CupertinoDatePicker
                : material.DatePickerDialog,
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('取消'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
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
