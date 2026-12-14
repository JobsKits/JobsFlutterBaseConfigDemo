import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证平台适配过程中主题与界面作用域仍能向下传递。

void main() {
  testWidgets(
    'adapted controls reuse the caller’s Material theme scopes',
    (
      tester,
    ) async {
      const scoped = Color(0xff376a44);
      const preferred = Color(0xff473766);
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: material.SwitchTheme(
              data: const material.SwitchThemeData(
                trackColor: WidgetStatePropertyAll(scoped),
              ),
              child: material.SliderTheme(
                data: const material.SliderThemeData(
                  activeTrackColor: scoped,
                ),
                child: Column(
                  children: [
                    material.Switch(
                      value: true,
                      onChanged: (_) {},
                    ).ui,
                    material.Switch(
                      value: true,
                      activeTrackColor: preferred,
                      onChanged: (_) {},
                    ).ui,
                    material.Slider(
                      value: 0.4,
                      onChanged: (_) {},
                    ).ui,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final switches = tester.widgetList<cupertino.CupertinoSwitch>(
        find.byType(cupertino.CupertinoSwitch),
      );
      expect(
        switches.map((control) => control.activeTrackColor),
        [
          scoped,
          preferred,
        ],
      );
      expect(
        tester
            .widget<cupertino.CupertinoSlider>(
              find.byType(cupertino.CupertinoSlider),
            )
            .activeColor,
        scoped,
      );
    },
    variant: _ios,
  );

  testWidgets(
    'Android sees both the source and adapted background scope',
    (
      tester,
    ) async {
      const fill = Color(0xff335577);
      await tester.pumpWidget(
        material.MaterialApp(
          home: cupertino.CupertinoPageScaffoldBackgroundColor(
            color: fill,
            child: Builder(
              builder: (context) {
                expect(
                  cupertino.CupertinoPageScaffoldBackgroundColor.maybeOf(
                    context,
                  ),
                  fill,
                );
                expect(
                  material.Theme.of(context).scaffoldBackgroundColor,
                  fill,
                );
                return const Text('Background');
              },
            ),
          ).ui,
        ),
      );
      expect(
        find.text('Background'),
        findsOneWidget,
      );
    },
    variant: _android,
  );

  testWidgets(
    'iOS messenger uses the same key, notice queue and dismissal result',
    (tester) async {
      final messenger = GlobalKey<material.ScaffoldMessengerState>();
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.ScaffoldMessenger(
            key: messenger,
            child: const material.Scaffold(
              body: Text('Page'),
            ),
          ).ui,
        ),
      );

      final scope = messenger.currentState!;
      final displayed = scope.showSnackBar(
        const material.SnackBar(
          content: Text('Notice'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Notice'),
        findsOneWidget,
      );
      expect(
        scope,
        same(messenger.currentState),
      );
      final context = tester.element(find.byType(material.SnackBar));
      expect(
        material.Theme.of(context).snackBarTheme.behavior,
        material.SnackBarBehavior.floating,
      );

      scope.hideCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(
        await displayed.closed,
        material.SnackBarClosedReason.hide,
      );
    },
    variant: _ios,
  );

  testWidgets(
    'iOS time-only picker returns TimeOfDay through the adapted dialog',
    (tester) async {
      material.TimeOfDay? result;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Builder(
              builder: (context) => material.TextButton(
                onPressed: () async {
                  result = await showJobsDialog<material.TimeOfDay>(
                    context: context,
                    builder: (_) => const material.TimePickerDialog(
                      initialTime: material.TimeOfDay(
                        hour: 9,
                        minute: 42,
                      ),
                      initialEntryMode: material.TimePickerEntryMode.dialOnly,
                      confirmText: 'Use time',
                    ).ui,
                  );
                },
                child: const Text('Choose time'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose time'));
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoDatePicker),
        findsOneWidget,
      );
      await tester.tap(find.text('Use time'));
      await tester.pumpAndSettle();
      expect(
        result,
        const material.TimeOfDay(
          hour: 9,
          minute: 42,
        ),
      );
    },
    variant: _ios,
  );
}

const _ios = TargetPlatformVariant({TargetPlatform.iOS});
const _android = TargetPlatformVariant({TargetPlatform.android});
