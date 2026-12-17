import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_getx/jobs_getx.dart';
import '../services/index.dart';

// 作用：集中声明主应用的 GetX 依赖，区分进程服务和随宿主释放的控制器。

abstract final class AppBindings {
  static Object? _settingsOwner;

  /// 只声明工厂。启动必需的服务由 Global.init 提前等待，其余按需取用。
  static void registerServices() {
    Get.lazyPutAsync<StorageService>(
      () => StorageService().init(),
      permanent: true,
    );
  }

  /// 宿主挂载后才监听设置，避免在启动失败或重试时持有已释放的模型。
  static void bindSettings(
    JobsDemoSettings settings, {
    required Object owner,
  }) {
    if (Get.isRegistered<AppSettingsController>()) {
      Get.find<AppSettingsController>().attach(settings);
    } else {
      Get.put<AppSettingsController>(
        AppSettingsController(settings),
        permanent: true,
      );
    }
    _settingsOwner = owner;
  }

  static void unbindSettings(Object owner) {
    // 新旧宿主可能复用同一份设置，只允许当前宿主移除监听。
    if (!identical(_settingsOwner, owner)) return;
    _settingsOwner = null;
    if (Get.isRegistered<AppSettingsController>()) {
      Get.delete<AppSettingsController>(force: true);
    }
  }
}
