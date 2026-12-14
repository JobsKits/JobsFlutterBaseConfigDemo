import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/range_slider_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证区间滑块的两个端点及其操作反馈。

void main() {
  testWidgets(
    'iOS range preserves bounds, divisions and drag callback lifecycle',
    (tester) async {
      const initial = material.RangeValues(20, 80);
      var selected = initial;
      final start = <material.RangeValues>[];
      final edits = <material.RangeValues>[];
      final end = <material.RangeValues>[];
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => material.RangeSlider(
            values: selected,
            min: 10,
            max: 90,
            divisions: 8,
            labels: material.RangeLabels(
              '${selected.start}',
              '${selected.end}',
            ),
            onChangeStart: start.add,
            onChanged: (range) {
              edits.add(range);
              setState(() => selected = range);
            },
            onChangeEnd: end.add,
          ).ui,
        ),
      );

      final sliders = find.byType(cupertino.CupertinoSlider);
      expect(
        sliders,
        findsNWidgets(2),
      );
      final lower = tester.widget<cupertino.CupertinoSlider>(sliders.first);
      expect(lower.min, 10);
      expect(lower.max, 90);
      expect(lower.divisions, 8);
      expect(lower.value, 20);
      expect(
        tester.widget<cupertino.CupertinoSlider>(sliders.last).value,
        80,
      );

      final rect = tester.getRect(sliders.first);
      await tester.dragFrom(
        Offset(
          rect.left + rect.width * 0.16,
          rect.center.dy,
        ),
        Offset(rect.width, 0),
      );
      await tester.pumpAndSettle();
      expect(
        start,
        [initial],
      );
      expect(
        edits.last,
        const material.RangeValues(80, 80),
      );
      expect(
        end,
        [const material.RangeValues(80, 80)],
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS exposes separate slider labels and preserves disabled controls',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        material.RangeSlider(
          values: const material.RangeValues(20, 80),
          min: 10,
          max: 90,
          onChanged: null,
        ).ui,
      );
      final sliders = tester.widgetList<cupertino.CupertinoSlider>(
        find.byType(cupertino.CupertinoSlider),
      );
      expect(
        sliders.map((slider) => slider.onChanged),
        [null, null],
      );
      expect(
        find.bySemanticsLabel('Lower bound'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Upper bound'),
        findsOneWidget,
      );
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS track tap updates the nearest division and cancelled drags can resume',
    (tester) async {
      const initial = material.RangeValues(20, 80);
      var selected = initial;
      final events = <String>[];
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => material.RangeSlider(
            values: selected,
            min: 10,
            max: 90,
            divisions: 8,
            onChangeStart: (_) => events.add('start'),
            onChanged: (next) {
              events.add('change');
              setState(() => selected = next);
            },
            onChangeEnd: (_) => events.add('end'),
          ).ui,
        ),
      );
      final lower = tester.getRect(
        find.byType(cupertino.CupertinoSlider).first,
      );
      final gesture = await tester.startGesture(
        Offset(
          lower.left + lower.width * 0.16,
          lower.center.dy,
        ),
      );
      await gesture.moveBy(const Offset(50, 0));
      await gesture.cancel();
      await tester.pump();
      expect(events.first, 'start');
      expect(events.last, 'end');

      events.clear();
      await tester.tapAt(
        Offset(
          lower.left + lower.width * 0.51,
          lower.center.dy,
        ),
      );
      await tester.pump();
      expect(
        selected,
        const material.RangeValues(50, 80),
      );
      expect(
        events,
        ['start', 'change', 'end'],
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS keyboard changes the selected endpoint by one division',
    (
      tester,
    ) async {
      material.RangeValues? result;
      await _pump(
        tester,
        material.RangeSlider(
          values: const material.RangeValues(20, 80),
          min: 10,
          max: 90,
          divisions: 8,
          onChanged: (next) => result = next,
        ).ui,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(
        result,
        const material.RangeValues(30, 80),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS preserves material ranges with unsupported custom styling',
    (
      tester,
    ) async {
      final source = material.RangeSlider(
        values: const material.RangeValues(0, 1),
        inactiveColor: const Color(0xFFAA0000),
        onChanged: null,
      );
      expect(
        source.ui,
        same(source),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android retains the original Material range slider',
    (
      tester,
    ) async {
      final source = material.RangeSlider(
        values: const material.RangeValues(0, 1),
        onChanged: null,
      );
      expect(
        source.ui,
        same(source),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

Future<void> _pump(WidgetTester tester, Widget slider) => tester.pumpWidget(
  material.MaterialApp(
    home: material.Scaffold(
      body: Center(
        child: SizedBox(
          width: 320,
          child: slider,
        ),
      ),
    ),
  ),
);
