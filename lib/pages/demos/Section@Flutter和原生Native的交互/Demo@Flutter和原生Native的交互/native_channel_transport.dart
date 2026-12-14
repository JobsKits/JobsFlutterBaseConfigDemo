import 'dart:async';
import 'package:flutter/services.dart';

// 作用：统一三种 Flutter 平台通道的通信，区分主引擎和原生承载的独立引擎。

enum NativeChannelKind {
  basic('BasicMessageChannel'),
  event('EventChannel'),
  method('MethodChannel');

  const NativeChannelKind(this.label);

  final String label;
}

enum NativeChannelScenario { nativePage, flutterPage, embedded }

const _prefix = 'com.jobs.demo/native_channels';

class NativeChannelTransport {
  const NativeChannelTransport(
    this.kind, {
    required this.hosted,
  });

  final NativeChannelKind kind;
  final bool hosted;

  // 主页面和原生承载页面运行在不同引擎，分别使用该引擎自己的 BinaryMessenger。
  String get _path => '$_prefix/${hosted ? 'hosted' : 'root'}';
  // 通道名和编解码器要与 iOS 一致。send 发送一条消息，等待对方处理并返回回复。
  BasicMessageChannel<Object?> get _basic => BasicMessageChannel(
    '$_path/basic',
    const StandardMessageCodec(),
  );
  // MethodChannel 通过方法名区分操作。事件示例通过单独的通道发出打开页面等指令。
  MethodChannel get _method => MethodChannel(
    '$_path/${kind == NativeChannelKind.event ? 'event_control' : 'method'}',
  );
  EventChannel get _event => EventChannel('$_path/event');

  Future<Map<String, Object?>> request(
    String action, [
    Map<String, Object?> values = const {},
  ]) async {
    final response = await (kind == NativeChannelKind.basic
        ? _basic.send({
            'action': action,
            ...values,
          })
        : _method.invokeMethod<Object?>(action, values));
    if (response is! Map) {
      throw MissingPluginException('$_path $action');
    }
    final data = Map<String, Object?>.from(response);
    if (data['error'] case final String error) {
      throw PlatformException(
        code: error,
      );
    }
    return data;
  }

  // 订阅时，EventChannel 通知 iOS 开始发送事件。取消最后一个订阅后，通知 iOS 停止。
  StreamSubscription<Object?> listenEvents({
    required void Function(Object?) onData,
    required void Function(Object, StackTrace) onError,
  }) => _event.receiveBroadcastStream().listen(
    onData,
    onError: onError,
  );

  // 注册回调接收原生主动发来的消息。传入 null 会注销平台通道的处理器。
  void listenMessages(void Function(Object?)? onData) {
    switch (kind) {
      case NativeChannelKind.basic:
        _basic.setMessageHandler(
          onData == null
              ? null
              : (message) async {
                  onData(message);
                  return {
                    'received': true,
                  };
                },
        );
      case NativeChannelKind.method:
        _method.setMethodCallHandler(
          onData == null
              ? null
              : (call) async {
                  if (call.method != 'nativeUpdate') {
                    throw MissingPluginException(call.method);
                  }
                  onData(call.arguments);
                  return {
                    'received': true,
                  };
                },
        );
      case NativeChannelKind.event:
        break;
    }
  }

  Future<Map<String, Object?>> load() async {
    // 引擎 run() 返回后，iOS 才能在其 messenger 挂载通道。
    for (var attempt = 0; ; attempt++) {
      try {
        return await request('load');
      } on MissingPluginException {
        if (attempt == 9) rethrow;
        await Future<void>.delayed(
          const Duration(
            milliseconds: 50,
          ),
        );
      }
    }
  }
}
