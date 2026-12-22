import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_contact_index/jobs_contact_index.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoAppBar;
import 'package:jobs_flutter_base_config/pages/demos/Section@实用UI@Sys/Demo@联系人字母索引/联系人字母索引.dart';
import 'package:material_ui/material_ui.dart';

// 作用：验证联系人头像配色、索引定位和当前组的交互。

void main() {
  test(
    'Avatar colors match the shared native palette',
    () {
      expect(
        jobsContactAvatarBackground('ＡＤＡ'),
        const Color(0xFF397348),
      );
      expect(
        jobsContactAvatarBackground('  Ada  '),
        const Color(0xFF397348),
      );
      expect(
        jobsContactAvatarBackground('Alex'),
        const Color(0xFFA45225),
      );
      expect(
        jobsContactAvatarBackground('Élodie'),
        const Color(0xFF8D4779),
      );
      expect(
        jobsContactAvatarBackground('E\u0301LODIE'),
        const Color(0xFF8D4779),
      );
      expect(
        jobsContactAvatarBackground('İpek'),
        const Color(0xFFA45225),
      );
      expect(
        jobsContactAvatarBackground('ΟΣ'),
        const Color(0xFFA45225),
      );
      expect(
        jobsContactAvatarBackground('ΟΣΑ'),
        const Color(0xFF546580),
      );
      expect(
        jobsContactAvatarBackground('陈小雨'),
        const Color(0xFF236B9B),
      );
      expect(
        jobsContactAvatarBackground('👩🏽‍💻 Mia'),
        const Color(0xFF546580),
      );
      expect(
        jobsContactAvatarBackground('007'),
        const Color(0xFF8B6416),
      );
      expect(
        jobsContactAvatarBackground(' \n '),
        const Color(0xFF546580),
      );
    },
  );

  testWidgets(
    'Contact index scales only the current navigable group',
    (
      tester,
    ) async {
      final selected = ValueNotifier<String?>('A');
      addTearDown(selected.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 90,
                child: ValueListenableBuilder(
                  valueListenable: selected,
                  builder:
                      (
                        context,
                        value,
                        _,
                      ) => JobsContactIndex(
                        sections: const ['A', 'B', 'C'],
                        available: const {'A', 'C'},
                        selected: value,
                        activeColor: Colors.green,
                        inactiveColor: Colors.grey,
                        onSelection: (section) => selected.value = section,
                      ),
                ),
              ),
            ),
          ),
        ),
      );
      double scale(String letter) => tester
          .widget<AnimatedScale>(find.byKey(ValueKey('contactIndex.$letter')))
          .scale;
      expect(
        scale('A'),
        1.15,
      );
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(selected.value, 'A');
      final first = tester.getCenter(find.text('A'));
      final last = tester.getCenter(find.text('C'));
      await tester.dragFrom(
        first,
        last - first,
      );
      await tester.pumpAndSettle();
      expect(selected.value, 'C');
      expect(
        scale('A'),
        1,
      );
      expect(
        scale('C'),
        1.15,
      );
    },
  );

  testWidgets(
    'Demo centers the rail below navigation and reports contact taps',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(
        top: 44,
        bottom: 34,
      );
      addTearDown(tester.view.reset);
      final tapped = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ContactIndexDemo(
            onContactTap: tapped.add,
          ),
        ),
      );

      // 公共导航外壳和内部的 Material 栏都继承 AppBar，只量一次实际占位。
      final bar = find.byType(JobsDemoAppBar);
      expect(bar, findsOneWidget);
      expect(
        find.descendant(of: bar, matching: find.byType(AppBar)),
        findsOneWidget,
      );
      final navigation = tester.getRect(bar);
      final a = find.byKey(const ValueKey('contactIndex.A'));
      final end = find.byKey(const ValueKey('contactIndex.#'));
      final railTop = tester.getTopLeft(a).dy;
      final railBottom = tester.getBottomRight(end).dy;
      expect(
        railTop,
        greaterThan(navigation.bottom + 40),
      );
      expect(
        railBottom,
        lessThan(844 - 34 - 40),
      );
      expect(
        tester.getTopLeft(find.widgetWithText(ListTile, 'Ada')).dy,
        greaterThan(navigation.bottom),
      );

      Finder avatar(String name) => find.descendant(
        of: find.widgetWithText(ListTile, name),
        matching: find.byType(CircleAvatar),
      );
      Finder glyph(String name, String initial) => find.descendant(
        of: avatar(name),
        matching: find.text(initial),
      );
      Finder snack(String name) => find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(name),
      );

      expect(
        glyph('Ada', 'A'),
        findsOneWidget,
      );
      expect(
        glyph('陈小雨', '陈'),
        findsOneWidget,
      );
      expect(
        tester.widget<CircleAvatar>(avatar('Ada')).backgroundColor,
        const Color(0xFF397348),
      );
      expect(
        tester.widget<CircleAvatar>(avatar('Ada')).foregroundColor,
        Colors.white,
      );
      await tester.tap(avatar('陈小雨'));
      await tester.pumpAndSettle();
      expect(
        snack('陈小雨'),
        findsOneWidget,
      );
      expect(
        tapped,
        ['陈小雨'],
      );

      await tester.tap(end);
      await tester.pumpAndSettle();
      expect(
        glyph('👩🏽‍💻 Mia', '👩🏽‍💻'),
        findsOneWidget,
      );
      expect(
        glyph('007', '0'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ListTile, '007'));
      await tester.pumpAndSettle();
      expect(
        snack('007'),
        findsOneWidget,
      );
      expect(
        tapped,
        ['陈小雨', '007'],
      );
    },
  );
}
