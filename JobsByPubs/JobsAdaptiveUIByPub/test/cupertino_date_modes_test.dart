import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:jobs_adaptive_ui/src/cupertino_date_modes.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证 iOS 日期选择模式适配后的选择行为。

void main() {
  testWidgets(
    'time preserves the anchored day, minute interval and endpoint bounds',
    (tester) async {
      final changes = <DateTime>[];
      await _mount(
        tester,
        cupertino.CupertinoDatePicker(
          mode: cupertino.CupertinoDatePickerMode.time,
          initialDateTime: DateTime(
            2026,
            12,
            8,
            10,
            30,
          ),
          minimumDate: DateTime(
            2026,
            12,
            8,
            10,
            20,
          ),
          maximumDate: DateTime(
            2026,
            12,
            8,
            11,
            35,
          ),
          minuteInterval: 15,
          use24hFormat: true,
          showTimeSeparator: true,
          selectableDayPredicate: (value) => value.minute != 45,
          onDateTimeChanged: changes.add,
        ),
      );

      final controls = find.byType(material.DropdownButton<int>);
      expect(
        controls,
        findsNWidgets(2),
      );
      expect(
        find.text(':'),
        findsOneWidget,
      );
      final minute = tester.widget<material.DropdownButton<int>>(controls.last);
      expect(
        minute.items!.map((item) => item.value),
        [0, 15, 30, 45],
      );
      expect(
        minute.items!.where((item) => item.enabled).map((item) => item.value),
        [30],
      );

      final hour = tester.widget<material.DropdownButton<int>>(controls.first);
      hour.onChanged!(9);
      expect(changes, isEmpty);
      hour.onChanged!(11);
      await tester.pump();
      expect(
        changes,
        [
          DateTime(
            2026,
            12,
            8,
            11,
            30,
          ),
        ],
      );
      tester.widget<material.DropdownButton<int>>(controls.last).onChanged!(15);
      await tester.pump();
      expect(
        changes.last,
        DateTime(
          2026,
          12,
          8,
          11,
          15,
        ),
      );
    },
  );

  testWidgets(
    '12-hour time preserves AM/PM and reports a local 24-hour value',
    (tester) async {
      DateTime? selected;
      await _mount(
        tester,
        cupertino.CupertinoDatePicker(
          mode: cupertino.CupertinoDatePickerMode.time,
          initialDateTime: DateTime(
            2026,
            12,
            8,
            10,
            30,
          ),
          minuteInterval: 15,
          onDateTimeChanged: (next) => selected = next,
        ),
      );
      final controls = find.byType(material.DropdownButton<int>);
      expect(
        controls,
        findsNWidgets(3),
      );
      final period = tester.widget<material.DropdownButton<int>>(controls.last);
      expect(period.value, 0);
      period.onChanged!(1);
      await tester.pump();
      expect(
        selected,
        DateTime(
          2026,
          12,
          8,
          22,
          30,
        ),
      );
    },
  );

  testWidgets(
    'dateAndTime disables unavailable days and adjusts within day bounds',
    (tester) async {
      DateTime? selected;
      await _mount(
        tester,
        cupertino.CupertinoDatePicker(
          mode: cupertino.CupertinoDatePickerMode.dateAndTime,
          initialDateTime: DateTime(
            2026,
            12,
            8,
            23,
            30,
          ),
          minimumDate: DateTime(
            2026,
            12,
            8,
            17,
          ),
          maximumDate: DateTime(
            2026,
            12,
            10,
            11,
          ),
          minuteInterval: 15,
          use24hFormat: true,
          selectableDayPredicate: (day) => day.day != 9,
          onDateTimeChanged: (next) => selected = next,
        ),
      );

      await tester.tap(find.byType(material.OutlinedButton));
      await tester.pumpAndSettle();
      final dialog = tester.widget<material.DatePickerDialog>(
        find.byType(material.DatePickerDialog),
      );
      expect(
        dialog.selectableDayPredicate!(DateTime(2026, 12, 9)),
        isFalse,
      );
      expect(
        dialog.selectableDayPredicate!(DateTime(2026, 12, 10)),
        isTrue,
      );
      await tester.tap(find.text('10'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        selected,
        DateTime(
          2026,
          12,
          10,
          11,
        ),
      );
    },
  );

  testWidgets(
    'monthYear respects order and returns the first day of an allowed month',
    (tester) async {
      DateTime? selected;
      await _mount(
        tester,
        cupertino.CupertinoDatePicker(
          mode: cupertino.CupertinoDatePickerMode.monthYear,
          dateOrder: cupertino.DatePickerDateOrder.ymd,
          initialDateTime: DateTime(2025, 12, 15),
          minimumDate: DateTime(2025, 11, 20),
          maximumDate: DateTime(2026, 3, 3),
          minimumYear: 2024,
          maximumYear: 2027,
          selectableDayPredicate: (day) => day.month != 2,
          onDateTimeChanged: (next) => selected = next,
        ),
      );

      final yearButton = find.byType(material.OutlinedButton);
      final monthMenu = find.byType(material.DropdownButton<int>);
      expect(
        tester.getTopLeft(yearButton).dx,
        lessThan(tester.getTopLeft(monthMenu).dx),
      );
      await tester.tap(yearButton);
      await tester.pumpAndSettle();
      expect(
        find.text('2024'),
        findsNothing,
      );
      expect(
        find.text('2027'),
        findsNothing,
      );
      await tester.tap(find.text('2026'));
      await tester.pumpAndSettle();
      expect(
        selected,
        DateTime(2026, 3),
      );
      final menu = tester.widget<material.DropdownButton<int>>(monthMenu);
      expect(
        menu.items!.where((item) => item.enabled).map((item) => item.value),
        [1, 3],
      );
      menu.onChanged!(1);
      await tester.pump();
      expect(
        selected,
        DateTime(2026, 1),
      );
    },
  );

  test(
    'custom overlay requests native fallback',
    () {
      final source = cupertino.CupertinoDatePicker(
        mode: cupertino.CupertinoDatePickerMode.time,
        onDateTimeChanged: (_) {},
        selectionOverlayBuilder: (
          context, {
          required columnCount,
          required selectedIndex,
        }) => const SizedBox.shrink(),
      );
      expect(
        adaptCupertinoDateMode(source),
        isNull,
      );
    },
  );

  testWidgets(
    'date mode preserves a custom selection overlay',
    (tester) async {
      final source = cupertino.CupertinoDatePicker(
        mode: cupertino.CupertinoDatePickerMode.date,
        onDateTimeChanged: (_) {},
        selectionOverlayBuilder: (
          context, {
          required columnCount,
          required selectedIndex,
        }) => const SizedBox.shrink(),
      );
      expect(
        source.ui,
        same(source),
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}

Future<void> _mount(
  WidgetTester tester,
  cupertino.CupertinoDatePicker source,
) async {
  await tester.pumpWidget(
    material.MaterialApp(
      home: material.Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            height: 180,
            child: adaptCupertinoDateMode(source),
          ),
        ),
      ),
    ),
  );
}
