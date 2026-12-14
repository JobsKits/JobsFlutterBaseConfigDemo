import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/selection_surface_ui.dart';
import 'package:jobs_adaptive_ui/src/slot_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证菜单选项的勾选、禁用和下拉回调。

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});

  testWidgets(
    'typed popup items keep checked, disabled and onTap semantics',
    (
      tester,
    ) async {
      final actions = <String>[];
      final plain = material.PopupMenuItem<String>(
        value: 'disabled',
        enabled: false,
        onTap: () => actions.add('disabled'),
        child: const Text('Unavailable'),
      ).ui;
      final material.PopupMenuItem<String> checkedSource =
          material.CheckedPopupMenuItem<String>(
            value: 'favorite',
            checked: true,
            onTap: () => actions.add('tapped'),
            child: const Text('Favorite'),
          );
      final checked = checkedSource.ui;
      expect(
        checked,
        isA<material.CheckedPopupMenuItem<String>>(),
      );
      expect(
        checked.represents('favorite'),
        isTrue,
      );
      final material.PopupMenuEntry<String> divider =
          const material.PopupMenuDivider(
            height: 18,
            indent: 7,
          ).ui;
      expect(
        divider.represents('favorite'),
        isFalse,
      );
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Center(
              child: material.PopupMenuButton<String>(
                onSelected: (value) => actions.add(value),
                itemBuilder: (context) => [checked, divider, plain],
                child: const Text('Open menu'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open menu'));
      await tester.pumpAndSettle();
      expect(
        find.byIcon(cupertino.CupertinoIcons.check_mark),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoButton),
        findsNWidgets(2),
      );

      await tester.tap(find.text('Unavailable'));
      await tester.pumpAndSettle();
      expect(actions, isEmpty);
      expect(
        find.text('Favorite'),
        findsOneWidget,
      );

      await tester.tap(find.text('Favorite'));
      await tester.pumpAndSettle();
      expect(
        actions,
        ['tapped', 'favorite'],
      );
      expect(
        find.text('Favorite'),
        findsNothing,
      );
    },
    variant: ios,
  );

  testWidgets(
    'typed popup items also work in the Cupertino popup owner',
    (
      tester,
    ) async {
      final actions = <String>[];
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Center(
            child: material.PopupMenuButton<String>(
              onSelected: actions.add,
              initialValue: 'on',
              itemBuilder: (context) => [
                const material.CheckedPopupMenuItem<String>(
                  value: 'on',
                  checked: true,
                  child: Text('Enabled color'),
                ).ui,
                const material.PopupMenuDivider(
                  height: 18,
                ).ui,
                const material.PopupMenuItem<String>(
                  value: 'off',
                  enabled: false,
                  child: Text('Disabled color'),
                ).ui,
              ],
              child: const Text('Options'),
            ).ui,
          ),
        ),
      );
      await tester.tap(find.text('Options'));
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoActionSheet),
        findsOneWidget,
      );
      expect(
        find.text('Disabled color'),
        findsOneWidget,
      );

      await tester.tap(find.text('Disabled color'));
      await tester.pumpAndSettle();
      expect(actions, isEmpty);
      await tester.tap(find.text('Enabled color'));
      await tester.pumpAndSettle();
      expect(
        actions,
        ['on'],
      );
    },
    variant: ios,
  );

  testWidgets(
    'typed dropdown label keeps owner selection and callback',
    (
      tester,
    ) async {
      String? selection;
      final actions = <String>[];
      final material.DropdownMenuItem<String> option =
          material.DropdownMenuItem<String>(
            value: 'pear',
            alignment: AlignmentDirectional.centerEnd,
            onTap: () => actions.add('tapped'),
            child: const Text('Pear'),
          ).ui;
      expect(
        option.alignment,
        AlignmentDirectional.centerEnd,
      );

      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Center(
            child: StatefulBuilder(
              builder: (context, setState) => material.DropdownButton<String>(
                value: selection,
                hint: const Text('Choose fruit'),
                onChanged: (value) => setState(() => selection = value),
                items: [
                  option,
                  const material.DropdownMenuItem<String>(
                    value: 'plum',
                    enabled: false,
                    child: Text('Plum'),
                  ).ui,
                ],
              ).ui,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose fruit'));
      await tester.pumpAndSettle();
      final plum = tester.element(find.text('Plum').last);
      expect(
        DefaultTextStyle.of(plum).style.color?.toARGB32(),
        cupertino.CupertinoColors.tertiaryLabel.resolveFrom(plum).toARGB32(),
      );
      await tester.tap(find.text('Plum').last);
      await tester.pumpAndSettle();
      expect(selection, isNull);
      expect(actions, isEmpty);

      await tester.tap(find.text('Pear').last);
      await tester.pumpAndSettle();
      expect(selection, 'pear');
      expect(
        actions,
        ['tapped'],
      );
    },
    variant: ios,
  );
}
