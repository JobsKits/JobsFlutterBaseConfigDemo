import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@状态管理/state_management_demo.dart'
    as demo;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证各状态管理计数器、重置、帮助路由和主题切换。

void main() {
  const approaches = [
    'setState',
    'ValueNotifier',
    'StreamBuilder',
    'GetX',
    'Provider',
    'Riverpod',
    'BLoC',
    'Cubit',
  ];

  Finder panel(String approach) =>
      find.byKey(ValueKey('state-counter-$approach'));

  Finder control(String approach, String control) => find.descendant(
    of: panel(approach),
    matching: find.byKey(ValueKey(control)),
  );

  String count(WidgetTester tester, String approach) =>
      tester.widget<Text>(control(approach, 'count')).data!;

  Future<void> tap(WidgetTester tester, Finder button) async {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    '独立入口的八种计数各自更新并归零',
    (tester) async {
      demo.main();
      await tester.pumpAndSettle();

      for (final approach in approaches) {
        expect(
          count(tester, approach),
          '0',
          reason: approach,
        );
        await tap(
          tester,
          control(approach, 'increment'),
        );
        expect(
          count(tester, approach),
          '1',
          reason: approach,
        );
      }
      for (final approach in approaches) {
        expect(
          count(tester, approach),
          '1',
          reason: approach,
        );
        await tap(
          tester,
          control(approach, 'reset'),
        );
        expect(
          count(tester, approach),
          '0',
          reason: approach,
        );
      }
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '目录进入后帮助独立推页，切换主题影响宿主且保留计数',
    (tester) async {
      final settings = JobsDemoSettings(
        themeMode: ThemeMode.light,
      );
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        JobsDemoApp(
          settings: settings,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => const demo.StateManagementPage(),
                ),
              ),
              child: const Text('打开状态管理'),
            ),
          ),
        ),
      );

      final open = find.text('打开状态管理');
      await tester.tap(open);
      await tester.pumpAndSettle();

      final increment = control('setState', 'increment');
      await tap(tester, increment);
      final light = tester.widget<Card>(panel('setState')).color;

      final theme = find.byKey(const ValueKey('demo-theme-action'));
      final help = find.byKey(const ValueKey('demo-description-action'));
      expect(
        tester.getCenter(theme).dx,
        greaterThan(tester.getCenter(help).dx),
      );
      await tester.tap(help);
      await tester.pumpAndSettle();
      expect(
        find.text(demo.stateManagementDescription),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        count(tester, 'setState'),
        '1',
      );

      await tester.tap(theme);
      await tester.pumpAndSettle();
      expect(
        settings.themeMode,
        ThemeMode.dark,
      );
      expect(
        tester.widget<Card>(panel('setState')).color,
        isNot(light),
      );
      expect(
        count(tester, 'setState'),
        '1',
      );

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(open)).brightness,
        Brightness.dark,
      );
      await tester.tap(open);
      await tester.pumpAndSettle();
      for (final approach in approaches) {
        expect(
          count(tester, approach),
          '0',
          reason: approach,
        );
      }
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}
