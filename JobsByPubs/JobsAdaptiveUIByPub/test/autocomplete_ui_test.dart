import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/autocomplete_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证自动补全输入、候选项和选择回调。

void main() {
  testWidgets(
    'iOS ignores stale async suggestions and selects the latest typed result',
    (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      final firstQuery = Completer<Iterable<_City>>();
      final secondQuery = Completer<Iterable<_City>>();
      final latest = _City('Osaka');
      _City? selected;

      await _pump(
        tester,
        material.Autocomplete<_City>(
          focusNode: focus,
          textEditingController: controller,
          displayStringForOption: (city) => city.name,
          optionsBuilder: (query) => switch (query.text) {
            'o' => firstQuery.future,
            'os' => secondQuery.future,
            _ => const <_City>[],
          },
          onSelected: (city) => selected = city,
        ).ui,
      );

      final field = find.byType(cupertino.CupertinoTextField);
      expect(field, findsOneWidget);
      expect(
        find.byType(cupertino.CupertinoTextFormFieldRow),
        findsOneWidget,
      );
      expect(
        find.byType(material.TextFormField),
        findsNothing,
      );
      expect(
        tester.widget<cupertino.CupertinoTextField>(field).focusNode,
        same(focus),
      );
      await tester.enterText(field, 'o');
      await tester.enterText(field, 'os');

      secondQuery.complete([latest]);
      await tester.pump();
      firstQuery.complete([_City('Outdated')]);
      await tester.pump();

      expect(
        find.byType(cupertino.CupertinoListTile),
        findsOneWidget,
      );
      expect(
        find.text('Outdated'),
        findsNothing,
      );
      await tester.tap(find.text('Osaka'));
      await tester.pumpAndSettle();

      expect(
        selected,
        same(latest),
      );
      expect(controller.text, 'Osaka');
      expect(
        find.byType(cupertino.CupertinoListTile),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      focus.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS keeps keyboard highlights visible and honors the upward overlay direction',
    (tester) async {
      String? selected;
      await _pump(
        tester,
        material.Autocomplete<String>(
          initialValue: const TextEditingValue(
            text: 'prefill',
          ),
          optionsMaxHeight: 88,
          optionsViewOpenDirection: OptionsViewOpenDirection.up,
          optionsBuilder: (query) => List.generate(
            20,
            (index) => 'Option $index',
          ),
          onSelected: (value) => selected = value,
        ).ui,
      );

      final field = find.byType(cupertino.CupertinoTextField);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'prefill',
      );
      await tester.enterText(field, 'query');
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Option 0')).dy,
        lessThan(tester.getTopLeft(field).dy),
      );

      for (var index = 0; index < 4; index++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(
        find.text('Option 4').hitTestable(),
        findsOneWidget,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(selected, 'Option 4');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS uses caller-provided editor and options builders',
    (
      tester,
    ) async {
      String? selected;
      await _pump(
        tester,
        material.Autocomplete<String>(
          fieldViewBuilder:
              (
                context,
                controller,
                focus,
                submit,
              ) => material.TextField(
                controller: controller,
                focusNode: focus,
                decoration: const material.InputDecoration(
                  hintText: 'City',
                ),
                onSubmitted: (_) => submit(),
              ),
          optionsBuilder: (_) => ['Amsterdam'],
          optionsViewBuilder:
              (
                context,
                select,
                options,
              ) => cupertino.CupertinoButton(
                onPressed: () => select(options.single),
                child: const Text('Choose city'),
              ),
          onSelected: (value) => selected = value,
        ).ui,
      );

      final editor = find.byType(cupertino.CupertinoTextField);
      expect(
        tester.widget<cupertino.CupertinoTextField>(editor).placeholder,
        'City',
      );
      await tester.enterText(editor, 'am');
      await tester.pump();
      expect(
        find.byType(cupertino.CupertinoListTile),
        findsNothing,
      );
      await tester.tap(find.text('Choose city'));
      await tester.pumpAndSettle();
      expect(selected, 'Amsterdam');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android keeps the original Material autocomplete',
    (
      tester,
    ) async {
      final source = material.Autocomplete<String>(
        optionsBuilder: (_) => [],
      );
      expect(
        source.ui,
        same(source),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

class _City {
  const _City(this.name);

  final String name;
}

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  material.MaterialApp(
    home: material.Scaffold(
      body: Center(
        child: SizedBox(
          width: 320,
          child: child,
        ),
      ),
    ),
  ),
);
