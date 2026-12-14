import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'commons/services/index.dart';

// 作用：按依赖顺序注册应用共用服务并恢复本机偏好。

/// 按依赖顺序注册 App 服务，再恢复本次启动所需的设置。
abstract final class Global {
  static Future<StorageService>? _loadingStorage;

  static Future<JobsDemoSettings> init() async {
    // 并发调用共用一次正在进行的读取，失败后也能清掉 Future 并重新初始化。
    final storage = await (_loadingStorage ??= _initializeStorage()
        .whenComplete(() {
          _loadingStorage = null;
        }));
    return AppInitializer.init(
      preferences: storage.preferences,
    );
  }

  static Future<StorageService> _initializeStorage() {
    if (Get.isRegistered<StorageService>()) {
      return Get.find<StorageService>().init();
    }
    // putAsync 等待初始化返回实例再注册，页面可在就绪后通过 Get.find 取用。
    return Get.putAsync<StorageService>(
      () => StorageService().init(),
      permanent: true,
    );
  }
}
