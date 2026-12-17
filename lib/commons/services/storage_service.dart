import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：提供 GetX 管理的本地偏好存储实例。

/// 给应用中的本地偏好读取提供同一个已初始化的实例。
class StorageService extends GetxService {
  late SharedPreferences _preferences;

  SharedPreferences get preferences => _preferences;

  /// 等系统偏好读取成功后再把服务交给 GetX，避免页面拿到未就绪的实例。
  Future<StorageService> init() async {
    _preferences = await SharedPreferences.getInstance();
    return this;
  }
}
