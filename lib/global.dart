import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'commons/bindings/index.dart';
import 'commons/services/index.dart';

// 作用：调度全局依赖注册，等待首屏必需的服务并恢复本机偏好。

abstract final class Global {
  static Future<JobsDemoSettings> init() async {
    AppBindings.registerServices();
    // 兼容宿主预先注入但尚未初始化的服务。首屏前等偏好就绪，页面可直接 find。
    final storage = Get.isRegistered<StorageService>()
        ? await Get.find<StorageService>().init()
        : await Get.findAsync<StorageService>();
    return AppInitializer.init(
      preferences: storage.preferences,
    );
  }
}
