import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：用 GetX 统一暴露应用主题和语言等全局设置。

/// 主应用通过 GetX 共享设置。独立 Demo 仍可直接复用同一份设置模型。
class AppSettingsController extends GetxController {
  AppSettingsController(this._settings);

  JobsDemoSettings _settings;
  JobsDemoSettings get settings => _settings;

  @override
  void onInit() {
    super.onInit();
    _settings.addListener(_sync);
    Get.locale = _settings.locale;
  }

  void attach(JobsDemoSettings settings) {
    if (identical(_settings, settings)) return;
    _settings.removeListener(_sync);
    _settings = settings;
    _settings.addListener(_sync);
    _sync();
  }

  void _sync() {
    Get.locale = _settings.locale;
    update();
  }

  @override
  void onClose() {
    _settings.removeListener(_sync);
    super.onClose();
  }
}
