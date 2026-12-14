import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_profile_interactions/jobs_profile_interactions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

// 作用：验证头像历史的查看、选择和返回交互。

void main() {
  testWidgets(
    'Video loading shows byte progress and stops when the page leaves',
    (tester) async {
      final pending = Completer<VideoPlayerController>();
      late ValueChanged<double?> progress;
      var cancelled = false;
      final video = (
        id: 'video',
        preview: _video,
        video: () => throw StateError('Downloaded video was expected'),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: JobsAvatarHistory(
                items: [video],
                onAvatarTap: () {},
                loadVideo:
                    (
                      item,
                      report,
                      stop,
                    ) {
                      progress = report;
                      unawaited(stop.then((_) => cancelled = true));
                      return pending.future;
                    },
              ),
            ),
          ),
        ),
      );
      await tester.drag(
        find.byType(JobsAvatarHistory),
        const Offset(0, 130),
      );
      await tester.pump();
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        isNull,
      );
      progress(0.42);
      await tester.pump();
      expect(
        find.text('下载中 42%'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(cancelled, isTrue);
      pending.completeError(StateError('Cancelled'));
    },
  );

  testWidgets(
    'Avatar tap opens media actions and cancel leaves selection intact',
    (tester) async {
      final chosen = <JobsMediaSource>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('下拉头像为轮播图'),
            ),
            body: JobsAvatarHistory(
              items: [
                (
                  id: 'first',
                  preview: _first,
                  video: null,
                ),
              ],
              onMediaSource: chosen.add,
            ),
          ),
        ),
      );
      final avatar = find.descendant(
        of: find.byType(JobsAvatarHistory),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getTopLeft(avatar).dy,
        greaterThan(tester.getBottomRight(find.byType(AppBar)).dy),
      );
      await tester.tap(avatar);
      await tester.pumpAndSettle();
      expect(
        find.byIcon(Icons.photo_library_outlined),
        findsOneWidget,
      );
      expect(
        find.byIcon(Icons.photo_camera_outlined),
        findsOneWidget,
      );
      final cancel = find.widgetWithText(FilledButton, '取消');
      final style = tester.widget<FilledButton>(cancel).style!;
      expect(
        style.foregroundColor!.resolve({}),
        Colors.white,
      );
      expect(
        style.backgroundColor!.resolve({}),
        const Color(0xFFB3261E),
      );
      expect(
        tester.getTopLeft(cancel).dy,
        greaterThan(tester.getBottomRight(find.text('照相')).dy),
      );
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(chosen, isEmpty);

      await tester.tap(avatar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('相册'));
      await tester.pumpAndSettle();
      expect(
        chosen,
        [JobsMediaSource.gallery],
      );

      await tester.tap(avatar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('照相'));
      await tester.pumpAndSettle();
      expect(
        chosen,
        [JobsMediaSource.gallery, JobsMediaSource.camera],
      );
    },
  );

  testWidgets(
    'Avatar drag clamps the header and data changes restart the photo timer',
    (tester) async {
      final photo1 = (
        id: 'first',
        preview: _first,
        video: null,
      );
      final photo2 = (
        id: 'second',
        preview: _second,
        video: null,
      );
      final video = (
        id: 'video',
        preview: _video,
        video: () => VideoPlayerController.asset('unused.mp4'),
      );
      final items = ValueNotifier<List<JobsAvatarMedia>>([
        photo1,
        photo2,
        video,
      ]);
      addTearDown(items.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: items,
              builder:
                  (
                    context,
                    media,
                    _,
                  ) => Align(
                    alignment: Alignment.topCenter,
                    child: JobsAvatarHistory(
                      items: media,
                      onAvatarTap: () {},
                    ),
                  ),
            ),
          ),
        ),
      );
      final header = find.byType(JobsAvatarHistory);
      final gesture = await tester.startGesture(tester.getCenter(header));
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 500));
      await tester.pump();
      expect(
        tester.getSize(header).height,
        272,
      );
      await gesture.up();
      await tester.pumpAndSettle();
      final page = find.byType(PageView);
      expect(page, findsOneWidget);
      await tester.pump(
        const Duration(
          seconds: 6,
        ),
      );
      expect(
        tester.widget<PageView>(page).controller!.page,
        0,
      );

      items.value = [photo1, photo2];
      await tester.pump();
      await tester.pump(
        const Duration(
          seconds: 5,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<PageView>(page).controller!.page,
        1,
      );

      items.value = [photo1, photo2, video];
      await tester.pump();
      await tester.pump(
        const Duration(
          seconds: 6,
        ),
      );
      expect(
        tester.widget<PageView>(page).controller!.page,
        1,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
}

Widget _first(BuildContext context) => const ColoredBox(
  color: Colors.orange,
);
Widget _second(BuildContext context) => const ColoredBox(
  color: Colors.green,
);
Widget _video(BuildContext context) => const ColoredBox(
  color: Colors.blue,
);
