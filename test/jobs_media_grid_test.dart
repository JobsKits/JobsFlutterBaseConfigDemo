import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart';
import 'package:jobs_media_grid/jobs_media_grid.dart';
import 'package:material_ui/material_ui.dart';

// 作用：验证媒体网格中的添加、删除及数量上限。

void main() {
  testWidgets(
    'Moments toggles likes, closes the menu outside and sends comments',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const JobsDemoApp(
          home: MomentsBrowserDemo(),
          showSettings: false,
        ),
      );
      await tester.pumpAndSettle();
      final more = find.byKey(const ValueKey('moments-more-0'));
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(
        find.text('点赞'),
        findsOneWidget,
      );
      await tester.tap(find.text('点赞'));
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(
        find.text('取消 1'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('moments-author-0')));
      await tester.pumpAndSettle();
      expect(
        find.text('取消 1'),
        findsNothing,
      );
      await tester.tap(more);
      await tester.pumpAndSettle();
      await tester.tap(find.text('评论'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        '示例评论',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(
        find.text('示例评论'),
        findsOneWidget,
      );
      expect(
        find.byType(TextField),
        findsNothing,
      );
    },
  );

  testWidgets(
    'add tile follows the media and is hidden at capacity',
    (
      tester,
    ) async {
      final media = List.generate(
        9,
        (index) => sample('photo-$index.jpg'),
      );
      const addKey = ValueKey('jobs.mediaGrid.add');
      final grid = JobsMediaGrid(
        items: media.take(8).toList(),
        editing: true,
        onChanged: (_) {},
      );
      await tester.pumpWidget(host(grid));
      await tester.pumpAndSettle();
      expect(
        find.byKey(addKey),
        findsOneWidget,
      );
      expect(
        tester.getCenter(find.byKey(addKey)).dx,
        greaterThan(tester.getCenter(find.byKey(ObjectKey(media[7]))).dx),
      );
      await tester.pumpWidget(
        host(
          JobsMediaGrid(
            items: media,
            editing: true,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(addKey),
        findsNothing,
      );
    },
  );

  testWidgets(
    'long press enables swap and drag-to-delete',
    (tester) async {
      final first = sample('first.jpg');
      final second = sample('second.jpg');
      var media = [first, second];
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => JobsMediaGrid(
              items: media,
              editing: true,
              onChanged: (value) => setState(() => media = value),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      var drag = await tester.startGesture(
        tester.getCenter(find.byKey(ObjectKey(first))),
      );
      await tester.pump(
        const Duration(
          milliseconds: 550,
        ),
      );
      expect(
        find.text('拖动到此处进行删除'),
        findsOneWidget,
      );
      await drag.moveTo(tester.getCenter(find.byKey(ObjectKey(second))));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      expect(
        media,
        [second, first],
      );

      drag = await tester.startGesture(
        tester.getCenter(find.byKey(ObjectKey(first))),
      );
      await tester.pump(
        const Duration(
          milliseconds: 550,
        ),
      );
      await drag.moveTo(tester.getCenter(find.text('拖动到此处进行删除')));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      expect(
        media,
        [second],
      );
      expect(
        find.text('拖动到此处进行删除'),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('jobs.mediaGrid.add')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'read-only long press opens a viewer that pages and closes by dragging',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final photo = sample('first.jpg');
      final other = sample('second.jpg');
      await tester.pumpWidget(
        host(
          JobsMediaGrid(
            items: [photo, other],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('jobs.mediaGrid.add')),
        findsNothing,
      );
      await tester.longPress(find.byKey(ObjectKey(photo)));
      await tester.pumpAndSettle();
      expect(
        find.byTooltip('关闭'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('1 / 2'),
        findsOneWidget,
      );
      await tester.fling(
        find.byType(PageView),
        const Offset(-460, 0),
        1200,
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('2 / 2'),
        findsOneWidget,
      );
      await tester.drag(
        find.byType(PageView),
        const Offset(0, 190),
      );
      await tester.pumpAndSettle();
      expect(
        find.byTooltip('关闭'),
        findsNothing,
      );
      semantics.dispose();
    },
  );
}

JobsGridMedia sample(String path) =>
    JobsGridMedia.asset(path, JobsGridMediaKind.photo);

Widget host(Widget grid) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 300,
        child: grid,
      ),
    ),
  ),
);
