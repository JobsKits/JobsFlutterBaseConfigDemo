import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoSettings;
import 'package:jobs_flutter_base_config/app.dart';
import 'package:jobs_flutter_base_config/app_bootstrap.dart';
import 'package:jobs_flutter_base_config/commons/index.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证启动期间的加载、失败重试和退出后的资源释放。

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const loading = ValueKey('app-bootstrap-loading');
  const retry = ValueKey('app-bootstrap-retry');

  testWidgets(
    '启动失败显示本地化提示，双击重试只执行一次并进入主 App',
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
    (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('en');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final firstAttempt = Completer<JobsDemoSettings>();
      final retryAttempt = Completer<JobsDemoSettings>();
      final settings = _ObservedSettings();
      var attempts = 0;

      await tester.pumpWidget(
        AppBootstrap(
          initialize: () =>
              ++attempts == 1 ? firstAttempt.future : retryAttempt.future,
        ),
      );
      expect(
        find.byKey(loading),
        findsOneWidget,
      );
      expect(
        find.byType(JobsApp),
        findsNothing,
      );
      expect(
        find.byType(Navigator),
        findsNothing,
      );

      firstAttempt.completeError(StateError('preference backend unavailable'));
      await tester.pump();
      await tester.pump();
      expect(
        find.byKey(loading),
        findsNothing,
      );
      expect(
        find.text(
          const JobsDemoStrings(Locale('en'))
              .text(AppLocalizations.startupFailed),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(retry));
      await tester.tap(find.byKey(retry));
      await tester.pump();
      expect(attempts, 2);
      expect(
        find.byKey(loading),
        findsOneWidget,
      );

      retryAttempt.complete(settings);
      await tester.pump();
      await tester.pump();
      expect(
        find.byType(JobsApp),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('splash')),
        findsOneWidget,
      );
      expect(
        find.byType(Navigator),
        findsOneWidget,
      );
      expect(
        tester
            .widgetList<Title>(find.byType(Title))
            .map((title) => title.title),
        contains(AppConfig.appName),
      );
      expect(
        tester.takeException(),
        isNull,
      );

      await tester.pumpWidget(const SizedBox());
      expect(settings.disposed, isTrue);
    },
  );

  testWidgets(
    '加载中离开，迟到的设置实例释放且不再挂载 App',
    (tester) async {
      final result = Completer<JobsDemoSettings>();
      final settings = _ObservedSettings();
      await tester.pumpWidget(
        AppBootstrap(
          initialize: () => result.future,
        ),
      );
      expect(
        find.byKey(loading),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox());
      result.complete(settings);
      await tester.pump();
      expect(settings.disposed, isTrue);
      expect(
        find.byType(JobsApp),
        findsNothing,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}

class _ObservedSettings extends JobsDemoSettings {
  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}
