import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证自适应菜单及分页表格的交互。

void main() {
  testWidgets(
    'the original controller opens the iOS menu and preserves result callbacks',
    (tester) async {
      final controller = MenuController();
      final events = <String>[];
      await tester.pumpWidget(
        material.MaterialApp(
          home: Center(
            child: material.MenuAnchor(
              controller: controller,
              onOpen: () => events.add('open'),
              onClose: () => events.add('close'),
              menuChildren: [
                material.MenuItemButton(
                  onPressed: () => events.add('save'),
                  child: const Text('Save'),
                ),
                const material.MenuItemButton(
                  child: Text('Unavailable'),
                ),
              ],
              child: const Text('Anchor'),
            ).ui,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(
        find.byType(cupertino.CupertinoMenuAnchor),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoMenuItem),
        findsNWidgets(2),
      );
      expect(
        tester
            .widget<cupertino.CupertinoMenuItem>(
              find.widgetWithText(
                cupertino.CupertinoMenuItem,
                'Unavailable',
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(
        events,
        ['open', 'save', 'close'],
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'Android uses a Material menu and preserves the Cupertino controller',
    (tester) async {
      final controller = MenuController();
      var chosen = false;
      await tester.pumpWidget(
        material.MaterialApp(
          home: Center(
            child: cupertino.CupertinoMenuAnchor(
              controller: controller,
              menuChildren: [
                cupertino.CupertinoMenuItem(
                  onPressed: () => chosen = true,
                  child: const Text('Save'),
                ),
              ],
              child: const Text('Anchor'),
            ).ui,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(
        find.byType(material.MenuAnchor),
        findsOneWidget,
      );
      expect(
        find.byType(material.MenuItemButton),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(chosen, isTrue);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'iOS paginated table uses typed key and loads only the active rows',
    (tester) async {
      final key = GlobalKey<material.PaginatedDataTableState>();
      final source = _TableSource();
      final pages = <int>[];
      addTearDown(source.dispose);

      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: SingleChildScrollView(
              child: material.PaginatedDataTable(
                key: key,
                header: const Text('Records'),
                columns: const [
                  material.DataColumn(
                    label: Text('Name'),
                  ),
                ],
                rowsPerPage: 2,
                availableRowsPerPage: const [1, 2, 3],
                onRowsPerPageChanged: (value) => source.selectedSize = value,
                onPageChanged: pages.add,
                source: source,
              ).ui,
            ),
          ),
        ),
      );
      expect(
        find.byType(Table),
        findsOneWidget,
      );
      expect(
        source.reads,
        [0, 1],
      );
      expect(
        find.text('Record 0'),
        findsOneWidget,
      );
      expect(
        find.text('Record 2'),
        findsNothing,
      );

      key.currentState!.pageTo(2);
      await tester.pumpAndSettle();
      expect(
        source.reads,
        [0, 1, 2, 3],
      );
      expect(
        pages,
        [2],
      );
      expect(
        find.text('Record 2'),
        findsOneWidget,
      );
      expect(
        find.text('Record 0'),
        findsNothing,
      );

      await tester.tap(find.text('Rows per page: 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(source.selectedSize, 1);

      source.bump();
      await tester.pumpAndSettle();
      expect(
        find.text('Record 2 +'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
}

class _TableSource extends material.DataTableSource {
  int? selectedSize;
  bool updated = false;
  final reads = <int>[];

  void bump() {
    updated = true;
    notifyListeners();
  }

  @override
  material.DataRow getRow(int index) {
    reads.add(index);
    return material.DataRow.byIndex(
      index: index,
      cells: [material.DataCell(Text('Record $index${updated ? ' +' : ''}'))],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => 5;

  @override
  int get selectedRowCount => 0;
}
