import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@系统能力与硬件通信/Demo@系统平台能力/系统平台能力.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
// The plugin exposes the injectable instance for tests.
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

// 作用：验证常亮开关、离开界面后的恢复及失败提示。

void main() {
  final control = find.byKey(const ValueKey('platform-keep-awake'));
  late _TestWakelock fake;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    fake = _TestWakelock();
    final real = wakelockPlusPlatformInstance;
    wakelockPlusPlatformInstance = fake;
    addTearDown(() => wakelockPlusPlatformInstance = real);
  });

  Future<void> show(WidgetTester tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    const events = MethodChannel('jobs_platform_lab/events');
    messenger.setMockMethodCallHandler(
      events,
      (_) async => null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(events, null));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      const JobsDemoApp(
        showSettings: false,
        home: SystemServicesLabDemo(),
        description: platformSystemDescription,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(control);
  }

  testWidgets(
    '常亮由用户开启，离开路由和退后台恢复原状态',
    (tester) async {
      await show(tester);
      expect(fake.toggles, isEmpty);

      await tester.tap(control);
      await tester.pumpAndSettle();
      expect(
        fake.toggles,
        [true],
      );

      await tester.tap(find.byKey(const ValueKey('demo-description-action')));
      await tester.pumpAndSettle();
      expect(
        fake.toggles,
        [true, false],
      );

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(
        fake.toggles,
        [true, false, true],
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(
        fake.toggles,
        [true, false, true, false],
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(
        fake.toggles,
        [true, false, true, false, true],
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(
        fake.toggles,
        [true, false, true, false, true, false],
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    '已有常亮保持原状，插件失败显示原因',
    (tester) async {
      fake.active = true;
      await show(tester);
      await tester.tap(control);
      await tester.pumpAndSettle();
      await tester.tap(control);
      await tester.pumpAndSettle();
      expect(fake.active, isTrue);
      expect(fake.toggles, isEmpty);

      fake.active = false;
      fake.rejectEnable = true;
      await tester.tap(control);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(control).value,
        isFalse,
      );
      expect(
        find.textContaining('test-wakelock-denied'),
        findsOneWidget,
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    '其它平台显示适用范围且无原生调用',
    (tester) async {
      await show(tester);
      expect(
        tester.widget<SwitchListTile>(control).onChanged,
        isNull,
      );
      expect(
        find.text('此演示支持 Android 和 iOS'),
        findsOneWidget,
      );
      expect(fake.toggles, isEmpty);
    },
    variant: const TargetPlatformVariant({TargetPlatform.linux}),
  );
}

class _TestWakelock extends WakelockPlusPlatformInterface {
  bool active = false;
  bool rejectEnable = false;
  final toggles = <bool>[];

  @override
  Future<bool> get enabled async => active;

  @override
  Future<void> toggle({required bool enable}) async {
    if (enable && rejectEnable) {
      throw PlatformException(
        code: 'test-wakelock-denied',
      );
    }
    active = enable;
    toggles.add(enable);
  }
}
