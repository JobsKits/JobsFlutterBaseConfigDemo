import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/commons/core/engagelab_app_badge.dart';

// 作用：验证 iOS 应用角标清零请求去重及失败后的恢复。

void main() {
  testWidgets(
    'iOS 只派发一次可等待的清零请求，并合并同时调用',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(
        _engagelab,
        (call) async {
          calls.add(call);
          return {
            'code': 0,
            'error': '',
          };
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(_engagelab, null));

      final first = resetEngagelabAppBadge();
      expect(
        resetEngagelabAppBadge(),
        same(first),
      );
      await first;

      expect(
        calls,
        hasLength(1),
      );
      expect(
        calls.single.method,
        'setBadge',
      );
      expect(
        calls.single.arguments,
        [0],
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'iOS 插件失败时调用正常结束，下一次仍可运行',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      var calls = 0;
      messenger.setMockMethodCallHandler(
        _engagelab,
        (_) async {
          if (++calls == 1) {
            throw PlatformException(
              code: 'not-configured',
            );
          }
          return {
            'code': 0,
          };
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(_engagelab, null));

      await resetEngagelabAppBadge();
      await resetEngagelabAppBadge();

      expect(calls, 2);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'Android 先确认厂商，Pixel 不走华为及荣耀角标',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <String>[];
      messenger.setMockMethodCallHandler(
        _deviceInfo,
        (call) async {
          calls.add(call.method);
          return {
            'manufacturer': 'Google',
            'brand': 'google',
          };
        },
      );
      messenger.setMockMethodCallHandler(
        _engagelab,
        (call) async {
          calls.add(call.method);
          return {
            'code': 0,
          };
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(_deviceInfo, null));
      addTearDown(() => messenger.setMockMethodCallHandler(_engagelab, null));

      await resetEngagelabAppBadge();

      expect(
        calls,
        ['getDeviceInfo'],
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}

const _engagelab = MethodChannel('flutter_plugin_engagelab');
const _deviceInfo = MethodChannel('dev.fluttercommunity.plus/device_info');
