import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/dialog_ui.dart';
import 'package:jobs_adaptive_ui/src/picker_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证对话框和操作菜单的按钮及返回值。

void main() {
  testWidgets(
    'both alert sources open the device dialog and preserve the result',
    (tester) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      for (final cupertinoSource in [false, true]) {
        bool? result;
        await tester.pumpWidget(
          _testApp((context) async {
            result = await showJobsDialog<bool>(
              context: context,
              builder: (context) {
                void confirm() => Navigator.pop(context, true);
                return cupertinoSource
                    ? cupertino.CupertinoAlertDialog(
                        title: const Text('Alert title'),
                        actions: [
                          cupertino.CupertinoDialogAction(
                            onPressed: confirm,
                            child: const Text('Confirm'),
                          ),
                        ],
                      ).ui
                    : material.AlertDialog(
                        title: const Text('Alert title'),
                        actions: [
                          material.TextButton(
                            onPressed: confirm,
                            child: const Text('Confirm'),
                          ),
                        ],
                      ).ui;
              },
            );
          }),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(
          find.byType(
            ios ? cupertino.CupertinoAlertDialog : material.AlertDialog,
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();
        expect(result, true);
      }
    },
    variant: _mobile,
  );

  testWidgets(
    'action sheet routes preserve selected value and cancellation',
    (
      tester,
    ) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      Future<String?>? result;
      await tester.pumpWidget(
        _testApp((context) {
          result = showJobsActionSheet<String>(
            context: context,
            builder: (context) => cupertino.CupertinoActionSheet(
              title: const Text('Actions'),
              actions: [
                cupertino.CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context, 'edit'),
                  child: const Text('Edit'),
                ),
              ],
              cancelButton: cupertino.CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ).ui,
          );
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        find.byType(
          ios ? cupertino.CupertinoActionSheet : material.BottomSheet,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(
        await result,
        'edit',
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        await result,
        isNull,
      );
    },
    variant: _mobile,
  );

  testWidgets(
    'date selection confirms selected day and returns null on cancellation',
    (tester) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final date = DateTime(2026, 6, 10);
      Future<DateTime?>? result;
      await tester.pumpWidget(
        _testApp((context) {
          result = showJobsDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(2026, 1),
            lastDate: DateTime(2026, 12, 31),
            selectableDayPredicate: (day) => day.day.isEven,
            confirmText: 'Confirm date',
            cancelText: 'Cancel date',
          );
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        find.byType(
          ios ? cupertino.CupertinoDatePicker : material.DatePickerDialog,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Confirm date'));
      await tester.pumpAndSettle();
      expect(
        await result,
        date,
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel date'));
      await tester.pumpAndSettle();
      expect(
        await result,
        isNull,
      );
    },
    variant: _mobile,
  );

  testWidgets(
    'inline date pickers keep the date range and source callback',
    (
      tester,
    ) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final initial = DateTime(2026, 6, 10);
      final first = DateTime(2026, 6, 1);
      final last = DateTime(2026, 6, 30);
      DateTime? selection;
      void onChanged(DateTime value) {
        selection = value;
      }

      final picker = ios
          ? material.CalendarDatePicker(
              initialDate: initial,
              firstDate: first,
              lastDate: last,
              onDateChanged: onChanged,
            ).ui
          : cupertino.CupertinoDatePicker(
              mode: cupertino.CupertinoDatePickerMode.date,
              initialDateTime: initial,
              minimumDate: first,
              maximumDate: last,
              onDateTimeChanged: onChanged,
            ).ui;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Center(
              child: picker,
            ),
          ),
        ),
      );

      if (ios) {
        final rendered = tester.widget<cupertino.CupertinoDatePicker>(
          find.byType(cupertino.CupertinoDatePicker),
        );
        expect(rendered.minimumDate, first);
        expect(rendered.maximumDate, last);
        rendered.onDateTimeChanged(last);
      } else {
        final rendered = tester.widget<material.CalendarDatePicker>(
          find.byType(material.CalendarDatePicker),
        );
        expect(rendered.firstDate, first);
        expect(rendered.lastDate, last);
        await tester.tap(find.text('30'));
        await tester.pumpAndSettle();
      }
      expect(selection, last);
    },
    variant: _mobile,
  );
}

const _mobile = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

Widget _testApp(void Function(BuildContext) open) => material.MaterialApp(
  home: material.Scaffold(
    body: Center(
      child: Builder(
        builder: (context) => material.TextButton(
          onPressed: () => open(context),
          child: const Text('Open'),
        ),
      ),
    ),
  ),
);
