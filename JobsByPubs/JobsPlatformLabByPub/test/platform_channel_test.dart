import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_platform_lab/jobs_platform_lab.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const events = MethodChannel('jobs_platform_lab/events');

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(JobsPlatformLab.methods, null);
    messenger.setMockMethodCallHandler(events, null);
  });

  test('原生通道与原生播放器使用各自的平台条件', () {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      final mobile =
          platform == TargetPlatform.android || platform == TargetPlatform.iOS;
      expect(JobsPlatformLab.hasNativePlayerView, mobile);
      expect(JobsPlatformLab.isHarmonyOS, platform.name == 'ohos');
      expect(
        JobsPlatformLab.hasNativeBridge,
        mobile || platform.name == 'ohos',
      );
    }
  });

  test('保留方法参数及原生端不支持状态', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.values.firstWhere(
      (platform) => platform.name == 'ohos',
      orElse: () => TargetPlatform.android,
    );
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(JobsPlatformLab.methods, (call) async {
      calls.add(call);
      if (call.method == 'ar.command') {
        throw PlatformException(code: 'unsupported');
      }
      return true;
    });
    expect(
      await JobsPlatformLab.invoke<bool>('motion.start', {'kind': 'device'}),
      isTrue,
    );
    expect(calls.single.arguments, {'kind': 'device'});
    await expectLater(
      JobsPlatformLab.invoke<void>('ar.command'),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'unsupported'),
      ),
    );
  });

  test('桌面平台不调用原生通道', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await expectLater(
      JobsPlatformLab.invoke<bool>('shake.start'),
      throwsUnsupportedError,
    );
  });

  test('多主题共享一个订阅，最后一个订阅释放后通知原生端', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(events, (call) async {
      calls.add(call.method);
      return null;
    });
    final motion = <Map<String, dynamic>>[];
    final shake = <Map<String, dynamic>>[];
    final a = JobsPlatformLab.events('motion').listen(motion.add);
    final b = JobsPlatformLab.events('shake').listen(shake.add);
    await Future<void>.delayed(Duration.zero);
    await messenger.handlePlatformMessage(
      events.name,
      const StandardMethodCodec().encodeSuccessEnvelope({
        'topic': 'shake',
        'time': 1.0,
        'data': {'event': 'shake'},
      }),
      null,
    );
    await Future<void>.delayed(Duration.zero);
    expect(motion, isEmpty);
    expect(shake.single['data'], {'event': 'shake'});
    await a.cancel();
    expect(calls, ['listen']);
    await b.cancel();
    await Future<void>.delayed(Duration.zero);
    expect(calls, ['listen', 'cancel']);
  });
}
