import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/hub_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@数据库/Section@原生数据库/Demo@跨端数据库JobsMobileDB/jobs_mobile_db.dart';
import 'package:material_ui/material_ui.dart';

// 作用：核对首页唯一入口、操作次序和页面销毁后的异步回调。
void main() {
  test('JobsMobileDB appears once in the database directory', () {
    final entry = hubDirectoryDemos.singleWhere(
      (demo) => demo.id == 'jobs-mobile-db',
    );
    expect(demoDirectoryGroup(entry), '数据库');
    expect(demoDirectorySwiftID(entry), 'JobsMobileDBDemoVC');
  });

  testWidgets('Offline confirmation is available only after sending', (
    tester,
  ) async {
    final actions = <String>[];
    await tester.pumpWidget(
      JobsDemoApp(
        title: 'JobsMobileDB',
        home: JobsMobileDBDemo(
          run: (request) async {
            expect(request['account'], 'A');
            final action = request['action'] as String;
            actions.add(action);
            await Future<void>.delayed(const Duration(milliseconds: 10));
            return {
              'ok': true,
              'verified': true,
              'version': 'test',
              'engine': 'test',
              'count': action == 'status'
                  ? 0
                  : action == 'seed'
                  ? 1000
                  : 1001,
              'pending': action == 'send' ? 1 : 0,
              'sent': action == 'ack' ? 1 : 0,
              'rows': [],
              'elapsedMs': 1.0,
            };
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    Finder button(String action) => find.byKey(ValueKey('jmdb.$action'));
    expect(tester.widget<FilledButton>(button('ack')).onPressed, isNull);
    for (final action in ['seed', 'send', 'ack', 'reopen']) {
      await tester.ensureVisible(button(action));
      await tester.tap(button(action));
      if (action == 'reopen') {
        await tester.pumpWidget(const SizedBox.shrink());
      }
      await tester.pumpAndSettle();
    }
    expect(actions, ['status', 'seed', 'send', 'ack', 'reopen']);
    expect(tester.takeException(), isNull);
  });
}
