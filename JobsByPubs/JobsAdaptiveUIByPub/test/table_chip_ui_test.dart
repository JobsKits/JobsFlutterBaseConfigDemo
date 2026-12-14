import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证表格、徽标和各类标签按钮的适配。

void main() {
  testWidgets(
    'iOS table retains sort and selection callbacks',
    (tester) async {
      (int, bool)? sort;
      bool? selection;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: material.DataTable(
              columns: [
                material.DataColumn(
                  label: const Text('Person'),
                  onSort: (index, ascending) => sort = (index, ascending),
                ),
              ],
              rows: [
                material.DataRow(
                  onSelectChanged: (value) => selection = value,
                  cells: const [material.DataCell(Text('Ava'))],
                ),
              ],
            ).ui,
          ),
        ),
      );
      expect(
        find.byType(Table),
        findsOneWidget,
      );
      expect(
        find.byType(material.DataTable),
        findsNothing,
      );
      await tester.tap(find.text('Person'));
      await tester.tap(find.text('Ava'));
      expect(
        sort,
        (0, true),
      );
      expect(selection, true);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'iOS chip keeps selection and delete separate and honors label visibility',
    (tester) async {
      bool? selected;
      var deleted = 0;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Column(
              children: [
                material.FilterChip(
                  label: const Text('Filter label'),
                  onSelected: (value) => selected = value,
                  onDeleted: () => deleted++,
                  deleteIcon: const Text('Remove filter'),
                ).ui,
                const material.Badge(
                  label: Text('Hidden count'),
                  isLabelVisible: false,
                  child: Text('Inbox'),
                ).ui,
              ],
            ),
          ),
        ),
      );
      expect(
        find.byType(cupertino.CupertinoButton),
        findsNWidgets(2),
      );
      expect(
        find.text('Inbox'),
        findsOneWidget,
      );
      expect(
        find.text('Hidden count'),
        findsNothing,
      );
      await tester.tap(find.text('Filter label'));
      expect(selected, true);
      expect(deleted, 0);
      await tester.tap(find.text('Remove filter'));
      expect(deleted, 1);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
}
