import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX命名路由示例一/home_controller.dart';

// 作用：为「GetX命名路由示例一」的 HomeBinding 注册页面进入时需要的控制器或服务。

// 定义了如何注入HomeController
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
    Get.lazyPut<HomeController>(() => HomeController());
    // 你可以在这里添加更多的依赖
  }
}
