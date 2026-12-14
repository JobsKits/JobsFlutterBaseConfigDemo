import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/dropdown_input_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证下拉菜单输入、表单状态与选择回调的平台行为。

void main() {
  testWidgets(
    'iOS dropdown retains controller, filtering and selection',
    (
      tester,
    ) async {
      final text = TextEditingController();
      final menu = MenuController();
      final selections = <int?>[];
      final queries = <String>[];
      await _mount(
        tester,
        material.DropdownMenu<int>(
          menuController: menu,
          controller: text,
          initialSelection: 1,
          requestFocusOnTap: true,
          enableFilter: true,
          filterCallback: (options, query) {
            queries.add(query);
            return options
                .where((item) => item.label.toLowerCase().contains(query))
                .toList();
          },
          onSelected: selections.add,
          dropdownMenuEntries: _entries,
        ).ui,
      );
      expect(text.text, 'Alpha');
      final field = find.byType(cupertino.CupertinoTextField);
      expect(field, findsOneWidget);
      expect(
        find.byType(material.DropdownMenu<int>),
        findsNothing,
      );
      menu.open();
      await tester.pumpAndSettle();
      expect(menu.isOpen, isTrue);
      expect(
        find.text('Gamma'),
        findsOneWidget,
      );

      // The input tap opens/closes the overlay. Text edits reopen it with the
      // filtered options.
      await tester.enterText(field, 'gam');
      await tester.pumpAndSettle();
      expect(
        queries,
        contains('gam'),
      );
      expect(
        find.text('Beta'),
        findsNothing,
      );
      await tester.tap(find.text('Gamma'));
      await tester.pumpAndSettle();
      expect(
        selections,
        [3],
      );
      expect(text.text, 'Gamma');
      expect(menu.isOpen, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      text.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS dropdown preserves disabled items and no-close behavior',
    (
      tester,
    ) async {
      final menu = MenuController();
      final selections = <int?>[];
      await _mount(
        tester,
        material.DropdownMenu<int>(
          menuController: menu,
          closeBehavior: material.DropdownMenuCloseBehavior.none,
          dropdownMenuEntries: _entries,
          onSelected: selections.add,
        ).ui,
      );
      await tester.tap(find.byIcon(cupertino.CupertinoIcons.chevron_down));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta'));
      expect(selections, isEmpty);
      await tester.tap(find.text('Gamma'));
      await tester.pumpAndSettle();
      expect(
        selections,
        [3],
      );
      expect(menu.isOpen, isTrue);
      menu.close();
      await tester.pumpAndSettle();
      expect(menu.isOpen, isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS dropdown advances over disabled options by keyboard',
    (
      tester,
    ) async {
      final focus = FocusNode();
      final menu = MenuController();
      final selections = <int?>[];
      await _mount(
        tester,
        material.DropdownMenu<int>(
          focusNode: focus,
          menuController: menu,
          dropdownMenuEntries: _entries,
          onSelected: selections.add,
        ).ui,
      );
      focus.requestFocus();
      menu.open();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        selections,
        [3],
      );
      expect(menu.isOpen, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      focus.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS dropdown restores local field text after recreation',
    (
      tester,
    ) async {
      await _mount(
        tester,
        const material.DropdownMenu<int>(
          restorationId: 'dropdown',
          dropdownMenuEntries: _entries,
          requestFocusOnTap: true,
        ).ui,
      );
      final field = find.byType(cupertino.CupertinoTextField);
      await tester.enterText(field, 'locally owned');
      await tester.pumpAndSettle();
      await tester.restartAndRestore();
      await tester.pumpAndSettle();
      expect(
        tester.widget<cupertino.CupertinoTextField>(field).controller!.text,
        'locally owned',
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'adaptive dropdown registers validation, selection, save and reset',
    (tester) async {
      final key = GlobalKey<FormState>();
      final field = GlobalKey<FormFieldState<int>>();
      final values = <int?>[];
      int? saved;
      await _mount(
        tester,
        Form(
          key: key,
          child: JobsAdaptiveDropdownFormField<int>(
            key: field,
            items: const [
              material.DropdownMenuItem(
                value: 1,
                child: Text('One'),
              ),
              material.DropdownMenuItem(
                value: 2,
                child: Text('Two'),
              ),
            ],
            hint: const Text('Choose'),
            validator: (value) => value == null ? 'Required' : null,
            onChanged: values.add,
            onSaved: (value) => saved = value,
          ).ui,
        ),
      );
      expect(
        key.currentState!.validate(),
        isFalse,
      );
      await tester.pump(
        const Duration(
          seconds: 1,
        ),
      );
      expect(
        find.text('Required'),
        findsOneWidget,
      );
      final button = find.widgetWithText(
        cupertino.CupertinoButton,
        'Choose',
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      final sheet = find.byType(cupertino.CupertinoActionSheet);
      expect(sheet, findsOneWidget);
      await tester.tap(
        find.descendant(
          of: sheet,
          matching: find.text('Two'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        field.currentState!.value,
        2,
      );
      expect(
        key.currentState!.validate(),
        isTrue,
      );
      key.currentState!.save();
      expect(saved, 2);
      expect(
        values,
        [2],
      );
      key.currentState!.reset();
      await tester.pumpAndSettle();
      expect(
        values,
        [2, null],
      );
      expect(
        field.currentState!.value,
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android retains Material dropdowns and form field',
    (
      tester,
    ) async {
      const menu = material.DropdownMenu<int>(
        dropdownMenuEntries: _entries,
      );
      expect(
        menu.ui,
        same(menu),
      );
      final editor = JobsAdaptiveDropdownFormField<int>(
        items: const [
          material.DropdownMenuItem(
            value: 1,
            child: Text('One'),
          ),
        ],
      ).ui;
      expect(
        editor,
        isA<material.DropdownButtonFormField<int>>(),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

const _entries = [
  material.DropdownMenuEntry(
    value: 1,
    label: 'Alpha',
  ),
  material.DropdownMenuEntry(
    value: 2,
    label: 'Beta',
    enabled: false,
  ),
  material.DropdownMenuEntry(
    value: 3,
    label: 'Gamma',
  ),
];

Future<void> _mount(WidgetTester tester, Widget child) => tester.pumpWidget(
  material.MaterialApp(
    restorationScopeId: 'root',
    home: material.Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 320,
          child: child,
        ),
      ),
    ),
  ),
);
