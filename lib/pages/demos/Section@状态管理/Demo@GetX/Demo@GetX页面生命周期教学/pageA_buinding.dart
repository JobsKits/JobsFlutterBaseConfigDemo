import 'package:get/get.dart';
import 'pageA_controllers.dart';

// 作用：为「GetX页面生命周期教学」的 PageaBuinding 注册页面进入时需要的控制器或服务。

class PageaBuinding extends Bindings {
  @override
  void dependencies() {
    // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
    Get.lazyPut<PageAControllers>(
      () => PageAControllers(),
    );
  }
}
