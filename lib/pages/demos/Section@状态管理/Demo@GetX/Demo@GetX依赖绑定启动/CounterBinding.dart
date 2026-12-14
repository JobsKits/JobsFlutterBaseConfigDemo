import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX依赖绑定启动/CounterController.dart';

// 作用：为「GetX依赖绑定启动」的 CounterBinding 注册页面进入时需要的控制器或服务。

/// 注册 Controller
class CounterBinding extends Bindings {
  @override
  void dependencies() {
    // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
    Get.lazyPut<CounterController>(() => CounterController());
  }
}
