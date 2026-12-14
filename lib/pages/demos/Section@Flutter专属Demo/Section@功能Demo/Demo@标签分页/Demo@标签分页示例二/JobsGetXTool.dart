import 'package:get/get.dart';

// 作用：为标签页取出已经注册的 GetX 控制器，或者把传进来的实例注册到 GetX。

/// 自动注册或获取 Controller（立即创建并返回）
/// 用法：
/// final MyController c = JobsFind(MyController());
T JobsFind<T extends GetxController>(
  T instance, {
  bool permanent = true,
}) {
  if (Get.isRegistered<T>()) {
    return Get.find<T>();
  } else {
    // put 立即注册传入的实例。permanent 由调用者决定是否让它在路由退出后保留。
    return Get.put<T>(
      instance,
      permanent: permanent,
    );
  }
}
