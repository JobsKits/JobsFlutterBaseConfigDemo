import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX命名路由示例一/home_controller.dart';

// 定义了如何注入HomeController
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    // 你可以在这里添加更多的依赖
  }
}
