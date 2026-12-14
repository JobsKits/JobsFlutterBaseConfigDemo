import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_plugin_engagelab/flutter_plugin_engagelab.dart';

// 作用：在支持的平台上清除 EngageLab 通知角标。

const _replyTimeout = Duration(
  seconds: 1,
);
const _engagelabChannel = 'flutter_plugin_engagelab';
const _deviceInfo = MethodChannel('dev.fluttercommunity.plus/device_info');

Future<void>? _pendingReset;

/// 清除当前应用的桌面角标，合并同时到达的请求。
Future<void> resetEngagelabAppBadge() {
  return _pendingReset ??= _reset().whenComplete(() {
    _pendingReset = null;
  });
}

Future<void> _reset() async {
  if (kIsWeb) return;
  try {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        // 此公开接口先设置 iOS 桌面角标，再回传 SDK 处理结果。
        final result = await FlutterPluginEngagelab.setBadge(0)
            .timeout(_replyTimeout);
        final code = result['code'];
        if (code != 0) developer.log('EngageLab 角标同步未确认：$code');
      case TargetPlatform.android:
        await _resetAndroidBadge();
      default:
        break;
    }
  } on Object catch (error, stackTrace) {
    // 角标是可选能力。插件缺失、未配置或未及时回调时继续启动应用。
    developer.log(
      'EngageLab 角标处理未完成',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

Future<void> _resetAndroidBadge() async {
  // 读取工程已注册的 device_info_plus 原生设备信息，无需新增权限。
  final info = await _deviceInfo
      .invokeMapMethod<String, Object?>('getDeviceInfo')
      .timeout(_replyTimeout);
  const supportedBrands = {'huawei', 'honor'};
  final supported = [info?['manufacturer'], info?['brand']].any(
    (value) =>
        value is String && supportedBrands.contains(value.trim().toLowerCase()),
  );
  if (!supported) return;

  // Android 插件仅在华为／荣耀重置角标。旧公开方法不返回 Future，
  // 原生处理器也不回传结果，直接单向派发可避免累积未完成的回复回调。
  final message = const StandardMethodCodec().encodeMethodCall(
    const MethodCall(
      'resetNotificationBadge',
      <Object?>[],
    ),
  );
  ServicesBinding.instance.platformDispatcher.sendPlatformMessage(
    _engagelabChannel,
    message,
    null,
  );
}
