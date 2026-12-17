library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

export 'src/ble_protocol.dart';

// 作用：封装 Flutter 与系统原生功能的调用和事件订阅。

/// Typed channel boundary. Unsupported platforms fail explicitly rather than
/// reporting simulated device data as a successful native call.
class JobsPlatformLab {
  JobsPlatformLab._();
  // Dart 和原生端使用同一个通道名称。MethodChannel 用于调用某个方法并
  // 等待结果，EventChannel 则让原生端在订阅期间连续发送事件。
  static const methods = MethodChannel('jobs_platform_lab/methods');
  static const _events = EventChannel('jobs_platform_lab/events');
  static Stream<Map<String, dynamic>>? _stream;
  // 官方 Flutter 的 TargetPlatform 不含 ohos，按枚举名兼容两套 SDK。
  static bool get isHarmonyOS =>
      !kIsWeb && defaultTargetPlatform.name == 'ohos';
  static bool get hasNativeBridge => hasNativePlayerView || isHarmonyOS;
  static bool get hasNativePlayerView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);
  // 第一次访问时创建事件流并缓存。各页面可对同一条流按 topic 过滤，
  // 页面销毁时取消自己建立的订阅。
  static Stream<Map<String, dynamic>> get allEvents => _stream ??= _events
      .receiveBroadcastStream()
      .map((event) => Map<String, dynamic>.from(event as Map));
  static Stream<Map<String, dynamic>> events(String topic) =>
      allEvents.where((event) => event['topic'] == topic);
  static Future<T?> invoke<T>(
    String method, [
    Map<String, dynamic> arguments = const {},
  ]) {
    if (!hasNativeBridge) {
      return Future.error(
        UnsupportedError(
          'Native bridge requires iOS, Android or OHOS: $method',
        ),
      );
    }
    // invokeMethod 把方法名和参数交给原生端，并用 Future 返回响应。
    // T 写调用方预期的结果类型，原生方法可以返回 null。
    return methods.invokeMethod<T>(method, arguments);
  }
}
