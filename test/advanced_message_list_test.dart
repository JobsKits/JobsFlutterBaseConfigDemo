import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_advanced_list/jobs_advanced_list.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/ui_parity_strings.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart';
import 'package:material_ui/material_ui.dart';

// 作用：验证消息列表的选中、批量删除、滑动操作和长按置顶。

void main() {
  testWidgets(
    'Selection confirmation keeps cancel and red delete in order',
    (
      tester,
    ) async {
      final model = JobsAdvancedListModel<String>().byEntries(const [
        JobsListEntry(
          id: 1,
          value: 'First',
        ),
        JobsListEntry(
          id: 2,
          value: 'Second',
        ),
      ]);
      addTearDown(model.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobsAdvancedList(
              model: model,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();

      final batchDelete = find.widgetWithIcon(IconButton, Icons.delete_outline);
      expect(
        tester.getCenter(find.byIcon(Icons.check)).dx,
        lessThan(tester.getCenter(batchDelete).dx),
      );
      final delete = find.widgetWithText(FilledButton, '删除');
      final cancel = find.widgetWithText(TextButton, '取消');
      await tester.tap(batchDelete);
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(delete).dx,
        lessThan(tester.getCenter(cancel).dx),
      );
      expect(
        tester.widget<FilledButton>(delete).style!.foregroundColor!.resolve({}),
        Colors.white,
      );
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(
        model.entries.map((entry) => entry.id),
        [1, 2],
      );

      await tester.tap(batchDelete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(
        model.entries.map((entry) => entry.id),
        [2],
      );
    },
  );

  testWidgets(
    'Trailing default delete and hold pin work with no checkbox UI',
    (
      tester,
    ) async {
      final model = JobsAdvancedListModel<String>().byEntries(const [
        JobsListEntry(
          id: 1,
          value: 'First',
        ),
        JobsListEntry(
          id: 2,
          value: 'Second',
        ),
      ]);
      addTearDown(model.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobsAdvancedList(
              model: model,
            ).byConfig(JobsAdvancedListConfig<String>().byCheckboxes(false)),
          ),
        ),
      );
      expect(
        find.byIcon(Icons.edit_outlined),
        findsNothing,
      );
      await tester.longPress(find.text('Second'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('置顶'));
      await tester.pumpAndSettle();
      expect(
        model.entries.last.pinned,
        isTrue,
      );
      expect(
        tester.getCenter(find.text('Second')).dy,
        lessThan(tester.getCenter(find.text('First')).dy),
      );

      await tester.drag(
        find.text('First'),
        const Offset(-100, 0),
      );
      await tester.pumpAndSettle();
      final reachableDelete = find
          .widgetWithIcon(IconButton, Icons.delete_outline)
          .hitTestable();
      expect(reachableDelete, findsOneWidget);
      await tester.tap(reachableDelete);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, '删除'));
      await tester.pumpAndSettle();
      expect(
        model.entries.single.value,
        'Second',
      );
    },
  );

  testWidgets(
    'Messages open a modal and switch to the grid cell builder',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatInboxDemo(),
        ),
      );
      final context = tester.element(find.byType(ChatInboxDemo));
      expect(
        find.text(uiTr(context, '一般站内信消息')),
        findsOneWidget,
      );
      await tester.tap(find.text(uiTr(context, '进阶系统消息页面')));
      await tester.pumpAndSettle();
      expect(
        find.byType(BottomSheet),
        findsOneWidget,
      );
      final fixture = find.text('${uiTr(context, '消息')} 1');
      expect(fixture, findsOneWidget);
      await tester.tap(find.byIcon(Icons.grid_view));
      await tester.pumpAndSettle();
      expect(
        find.byType(GridView),
        findsOneWidget,
      );
      expect(fixture, findsOneWidget);
    },
  );
}
