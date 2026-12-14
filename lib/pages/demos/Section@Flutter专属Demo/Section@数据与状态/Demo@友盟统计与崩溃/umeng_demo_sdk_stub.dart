import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo_sdk_client.dart';

// 作用：为缺少原生友盟插件的平台提供不可用状态。

UmengSdkClient createUmengSdkClient() => _UnsupportedUmengSdk();

class _UnsupportedUmengSdk implements UmengSdkClient {
  @override
  bool get isSupported => false;
  @override
  String get platformLabel => 'Web / 未适配平台';
  @override
  Future<void> initialize(void Function(Object, StackTrace?) onError) async {
    throw UnsupportedError('友盟演示目前仅在 Android / iOS 宿主接入 SDK');
  }

  @override
  void trackEvent(String eventId, Map<String, Object> properties) {}
  @override
  void signIn(String userId) {}
  @override
  void signOut() {}
  @override
  void pageStart(String name) {}
  @override
  void pageEnd(String name) {}
  @override
  void captureException(Exception exception, StackTrace stack) {}
  @override
  void captureUnhandled(Object error, StackTrace stack) {}
}
