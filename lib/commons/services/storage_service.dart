import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：提供 GetX 管理的本地偏好存储实例。

/// 给应用中的本地偏好读取提供同一个已初始化的实例。
class StorageService extends GetxService {
  late SharedPreferences _preferences;

  SharedPreferences get preferences => _preferences;

  /// SharedPreferences 异步读取系统偏好。返回服务实例，供 Get.putAsync 注册。
  Future<StorageService> init() async {
    _preferences = await SharedPreferences.getInstance();
    return this;
  }
}
